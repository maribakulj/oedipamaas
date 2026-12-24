# NOYAU 0.4 : le contrat (06/12/2026)

**Statut.** Contrat d'implémentation de la version 0.4 du noyau, validée par la propriétaire le 06/12 (« je valide le passage à
NOYAU 0.4 et l'introduction de `K:fondement/2`, sous réserve que son contrat soit précisément défini et testé »). Écrit par
l'architecte formel ; il prolonge `docs/NOYAU.md` (0.3), qui reste en vigueur pour tout ce que ce texte ne modifie pas. Il sera
fondu dans `docs/NOYAU.md` quand la tranche 1 sera implémentée, testée et revue. Les cas exécutables sont dans
`tests/plunit/donnees_noyau04/cas_0_4.pl` ; le contre-exemple E3 dans `tests/plunit/donnees_noyau04/k_atomes_e3.pl`.

## Les arbitrages de l'orchestrateur sur les trois questions de l'architecte (06/12)

Ils restent dans le cadre des décisions de la propriétaire du 06/12 ; ce qui reste à la propriétaire est dit.
- **Q1, l'exhaustivité d'un inventaire en production.** Le mécanisme est implémenté sous ses deux formes : une relation
  `exhaustivite` par mot (option A) et une règle d'exhaustivité par ressource et par périmètre, qualifiée comme la règle de
  passage (option B). **Aucune n'est attestée** : une attestation demande un relecteur humain nommé. Sans elle, une conclusion
  lexicale porte `sens_inventorie` ; c'est la conséquence voulue de « l'exhaustivité éventuelle doit être une propriété
  justifiée ». La mesure de couverture des sens, qui préparerait une règle B pour les noms anglais de WordNet, est faite ;
  **le seuil et le relecteur restent à la propriétaire.** L'option C (`convention_d30`) ne sert qu'aux comparaisons avec 0.3,
  et elle est affichée dans `K:version/1` et dans la sortie.
- **Q2, les noms propres (tranche 2).** Option A : `nom/2` est un atome d'identité ; une clôture des désignations ne vient que
  d'une désignation attestée exhaustive. L'option C (une règle de clôture qualifiée) attend une mesure ; B attend un cas réel.
- **Q3, les preuves conditionnelles trouvées avant une interruption.** Option B : elles sont rendues dans
  `diagnostic.preuves_avant_interruption`, vérifiées, avec la mention « calcul incomplet », hors de `codes`, de tout statut et
  de toute mesure de rappel. Cela applique la demande de la propriétaire de conserver les résultats conditionnels (D32 tient :
  le statut reste `incomplet`).

## Les précisions de l'orchestrateur (06/12, après la lecture du banc de tests)

Six points que le contrat laissait ouverts, relevés par l'ingénieur de tests ; ils valent pour les deux moteurs, le vérificateur et l'oracle.
1. **L'arité.** `satisfaction:solutions_classees/5` et la vue du moteur de référence prennent les options en dernier argument,
   dont `langue_requete(LQ)` (obligatoire) : `solutions_classees(K, G, Q, Options, Vue)`. La forme `/4` de 0.3 n'existe plus pour 0.4.
2. **Les faits de `negation_non_etablie` (§ 3.3).** `Faits` compte aussi les faits `sens(…)` des deux nœuds du couple, quand ce sont
   des faits de K non certains (même définition des faits d'un chemin qu'au § 3.1).
3. **INC-4 (§ 2).** « Aucune `negation_non_etablie` de la preuve ne trouve de couple relié » se lit : pour chaque négation N dont
   l'hypothèse `negation_non_etablie(L, A, Faits)` figure dans la preuve, en tenant pour certains les faits des hypothèses
   `connaissance(…)` de la preuve, aucun couple (n, s) de N n'est relié par des pas certains ; sinon la preuve réunit des
   hypothèses incompatibles.
4. **Le sens témoin S0 d'une couverture (§ 3.2).** Il n'a pas de règle propre : il fait partie de l'appui
   (`couverture(W, S0, Chemins)`), donc du rangement des candidats (nombre d'hypothèses, puis ordre standard de
   (Hypothèses, Appui)) ; la première combinaison conjointe (INC-1) le fixe. Le cas c28 en découle.
5. **Les raisons de rejet (§ 5).** Une nature changée en `lecture_sens` et une hypothèse `sens_suppose` en trop sont rejetées
   par le contrôle `hypotheses` (V1 pour la nature, V5 pour l'ensemble).
6. **INV-X1 (§ 1.3).** Lu à la lettre : un `exhaustif` de fondement `attestee` n'a que des membres de fondement `attestee` ; un
   inventaire dont un membre est fondé par un postulat ne peut être déclaré exhaustif que par un postulat.

## Corrections de l'orchestrateur après l'audit de sûreté (06/12)

L'audit de sûreté de la tranche 1 a relevé deux contradictions du contrat avec les garanties de la propriétaire. Elles
sont tranchées ici. Ce sont des corrections : elles ne décident rien de nouveau, elles appliquent le § 3.3 et la directive
du 06/12 (« l'inventaire des sens n'est pas exhaustif sans justification »). Le texte d'origine de la précision 3 est
gardé plus haut, pour l'histoire.

7. **INC-4 remplace la précision 3 (lecture B).** La lecture littérale de la précision 3 se contredit. Elle ne regarde
   que les pas, alors que, depuis la précision 2, une négation est « par connaissance » dès qu'un fait `sens` du couple est
   incertain. Une `negation_non_etablie` devenait ainsi incompatible avec elle-même, même dans une preuve sans hypothèse
   de connaissance. Cela contredit le § 3.3 (« ne retire aucune lecture »).
   - **Nouvelle lecture.** Pour chaque négation N dont l'hypothèse `negation_non_etablie(L, A, Faits)` figure dans la
     preuve, on tient pour certains les faits des hypothèses `connaissance(…)` de la preuve, et l'on recalcule le
     classement de N selon le § 3.3. Si N devient **certaine** ou **possible par lecture**, la preuve réunit des
     hypothèses incompatibles. « Relié » se lit donc au sens du § 3.3 : des pas `inclus` certains et des faits de sens
     certains, quand ce sont des faits de K.
   - **Pourquoi pas une lecture plus faible.** Une lecture qui ne rejetterait la preuve que si N devient certaine
     garderait une preuve dont la dépendance à une lecture (`negation_autre_sens`) n'est pas déclarée. Une hypothèse
     disparaîtrait, ce qui contredit G2.
   - **Conséquence.** Une preuve sans hypothèse de connaissance ne déclenche jamais INC-4 au titre de ses négations non
     établies.
8. **INC-4 couvre aussi les prémisses des contraintes.** L'existence des entités citées par les justifications
   `etablie(distinct(E1, E2))` et `nombre(E)` est une prémisse citée (§ 2 : « existence d'un porteur »). Elle ne doit pas
   devenir niée de façon certaine sous les faits de connaissance de la preuve.
9. **Un mot retenu n'est pas un repli exhaustif (§ 1.4, § 3.1 à 3.3).** En `attestees_seules`, un mot dont un sens est
   non attesté, contesté ou ouvert n'a aucun `sens/4`. Le repli D20 en faisait un inventaire certainement exhaustif, si
   bien que le mode conservateur concluait plus fort que `complet` : « un bat … pas de bat » donnait `contradictoire`, et
   non `etablie_sous_hypotheses`. Or on sait qu'un tel inventaire n'est pas complet, puisque des sens ont été retirés.
   - **K expose la retenue.** On ajoute la primitive `K:retenu(L, Cat, Mot)` : dans la langue L, des sens de Mot existent
     dans les ressources mais ne sont pas visibles dans ce mode. Elle est vide en `complet` et dans l'adaptateur
     historique sans option. Elle est définie pour chaque (langue, catégorie, clé) retenu en `attestees_seules`. K calcule
     lui-même la clé, comme pour `sens/4`.
   - **Le repli d'un mot retenu reste `mot(L, W)`, mais il n'est pas exhaustif.**
     - Au § 3.2, il ajoute `sens_inventorie(O, W)` (nature `inventaire_non_exhaustif`).
     - Au § 3.3, une négation qui le touche n'est pas certaine. Elle est **possible par lecture**
       (`negation_autre_sens`) quand elle le serait si le repli était exhaustif.
     - Aucune hypothèse de connaissance n'apparaît : le mode reste sans hypothèse de connaissance.
   - Le repli d'un mot absent de toute ressource garde la règle D20 inchangée.
   - **Vérification.** Le vérificateur recalcule `K:retenu/3` comme le reste.

10. **Un mot retenu garde ses sens attestés (§ 1.4, INV-K4). Précision de la propriété du mode conservateur.** Le test de
    propriété du point 9 a trouvé deux contre-exemples. Ils sont gardés comme cas (`test_noyau_04_audit.pl`, décalage 202,
    cas 114 et 119).
    - **Cas 114 : un défaut, corrigé ici.** Le texte dit « a chair … no coin » ; coin a un sens attesté c7, partagé avec
      chair, et un sens proposé. En `attestees_seules`, coin était retenu et perdait *aussi* son sens attesté. La négation
      ne touchait donc plus rien, et le statut était `etablie`. Avec la seule connaissance attestée, elle est pourtant
      possible par lecture (`negation_autre_sens`). Le mode conservateur jetait ainsi une connaissance attestée.
      **Correction :** en `attestees_seules`, un mot retenu garde ses sens attestés (et ses sens fondés par un postulat).
      Il perd ses sens non attestés, contestés ou ouverts, ainsi que tout `exhaustif`, et il est déclaré `retenu/3`. Sans
      `exhaustif`, les règles du § 3.2 et du § 3.3 suffisent :
      - en R1, il ajoute `sens_inventorie` ;
      - une négation qui le touche n'est jamais certaine.

      Seul un mot retenu sans aucun sens visible prend le repli `mot(L, W)` non exhaustif du point 9.
      **INV-K4** devient : un mot retenu n'a aucun `exhaustif/1`, et ses `sens/4` visibles sont tous certains.
    - **Cas 119 : une différence légitime, pas un défaut.** Le texte dit « … pas de b1 » ; b1 n'a qu'un sens contesté, qui
      atteint chair. En `complet`, la négation est possible par connaissance (`negation_non_etablie`). En `attestees_seules`,
      b1 n'a aucun sens visible : la négation ne touche rien, et le statut est `etablie`.
      - Cela suit la convention de toute la négation, depuis D20 et D30 : une négation ne touche que les atomes qu'un sens
        connu relie. Un sens qui manque, comme un mot inconnu ou un inventaire non exhaustif en `complet`, n'est jamais
        supposé relier.
      - Le mode `attestees_seules` est conservateur pour les conclusions positives, qui n'emploient que la connaissance
        attestée. Il ne l'est pas pour la négation : une connaissance incertaine absente ne peut pas affaiblir.
      - Ajouter une connaissance incertaine ne peut qu'ajouter des hypothèses. C'est pourquoi `attestees_seules` peut être
        plus fort que `complet` en présence d'une négation.
    - **La propriété testée** devient :
      - (b1) en `attestees_seules`, aucune négation n'est certaine à travers un mot retenu, et toute preuve qui emploie un mot
        retenu en appui positif porte `sens_inventorie` ;
      - (b2) sur un texte sans négation **et un K sans alias non certain visible en `complet`**, le statut en `attestees_seules`
        n'est jamais plus fort que celui en `complet` (domaine restreint par les arbitrages de la propriétaire du 19/12, Q-A2 (a) :
        « restreindre formellement la propriété b2 au domaine où elle est valide »).

      La propriété d'origine (b), « jamais plus fort, même avec une négation », n'est pas une conséquence du contrat. Les
      deux contre-exemples restent comme cas unitaires : 114 avec son attendu corrigé, 119 avec la différence déclarée.
    - **Contre-modèle de (b2) hors de son domaine : CF3-03 / F3-X, une différence légitime (Q-A2 (a), 19/12).** Le K déclare deux
      individus, AMNON (i_a) et ABSALOM (i_b), chacun avec son `exhaustif(designe)`, et un alias seulement proposé `alias(i_a, i_b)` ;
      aucun `distincts`. Le texte est sans négation. En `complet`, INC-6 lit l'alias proposé : un alias possible rapproche les deux
      individus, et le statut est `non_certifiee`. En `attestees_seules`, l'alias proposé est masqué, plus rien ne rapproche les deux
      individus, et le statut est `etablie`. **Cause :** INC-6 lit les alias quelconques ; une connaissance incertaine ajoutée
      peut donc retirer une preuve, et `attestees_seules`, qui la masque, peut être plus fort que `complet` même sur un texte sans
      négation. Comme pour le cas 119, ce n'est pas un défaut : le mode masque une information incertaine pertinente, et (b2)
      n'est affirmée que là où cela ne peut pas arriver, dans un K sans alias non certain visible en `complet`. Le cas reste en test
      (`cf3_03`, `tests/plunit/donnees_campagne_a/ksa_cas.pl`), attendu inchangé.
    - **Fiabilité sous masquage (R2-3).** La sortie ne peut pas dire, pour un code donné, si le masquage a été pertinent sans recalculer
      en `complet`. Règle conservatrice (arbitrages de la propriétaire du 19/12, Q-A2 (a) : une conclusion devenue plus forte uniquement par
      masquage d'une information incertaine pertinente n'est pas fiable pour l'entraînement sans vérification complémentaire) : un code
      tiré d'un K en mode `attestees_seules` est `exploitable: false`, raison « K en mode attestees_seules : information incertaine
      masquée (vérification en mode complet requise) » ; la vérification complémentaire est le calcul sur la vue `complet`. Le code reste
      rendu en entier. Le K de production est en `complet` (aucun effet) ; un K d'usage `tests` garde la raison « K d'essai ».

11. **L'ordre des preuves (§ 3.4, § 9).** L'audit du différentiel (06/12) a montré que les 27 désaccords entre la
    référence et l'oracle venaient seulement de l'ordre des preuves dans `resultat/3`. Les trois composants donnent les
    mêmes preuves.
    - **Ordre d'une sortie.** Les preuves d'un résultat sont rendues dans l'**ordre standard des termes `preuve/6`**. C'est
      l'ordre du moteur optimisé actuel. Le moteur de référence et l'oracle rangent leurs preuves de la même façon, et
      « la première preuve » du § 9 est la première dans cet ordre.
    - **Comparaison.** Le différentiel compare les ensembles de preuves entiers, puis l'ordre, en deux mesures distinctes.
      Un accord sur la première preuve seule n'est plus un critère.
12. **Les faits d'un chemin forment un ensemble (§ 3.1).** Quand le type T a le même mot et la même langue que
    l'assertion, et que S0 = Sn, les faits `sens(LT,Cat,W,S0)` et `sens(LQ,Cat,T,Sn)` sont un seul et même fait. Il compte
    une fois dans le nombre de faits non certains. Le chemin canonique est donc `[S0]`, et non un chemin plus long. C'est
    la lecture de la référence ; le moteur optimisé et l'oracle sont corrigés en ce sens.

13. **Un K à périmètre restreint n'a pas de repli exhaustif (§ 3.1 à 3.3, D20).** La qualification du 06/12
    (`/home/user/donnees/bancs_phase1/v3/mesure_noyau04_c0db07c/`) a trouvé ce défaut de sûreté.
    - **Le défaut.** Avec le K vertical (`perimetre(iconographie_fr)`), un mot anglais hors du périmètre n'a aucun
      `sens/4`. Il prenait donc le repli D20, réputé exhaustif. On obtenait des `etablie` sans hypothèse par la seule
      identité des mots :
      - sa-015#2, que la référence dit faux ;
      - 6 autres cas que la référence ne dit pas vrais.

      Avec le K historique sans convention, les mêmes paires étaient conditionnelles ou faibles.
    - **Pourquoi c'est une fermeture injustifiée.** Ce mot n'est absent du K que parce que le périmètre l'exclut, pas parce
      qu'aucune ressource ne le connaît. Clore son inventaire est une fermeture sans information suffisante.
    - **La primitive `K:lexique_partiel(L)`.** Un K déclare par elle que, dans la langue L, un mot sans `sens/4` peut avoir
      des sens dans des ressources hors de son périmètre.
      - Un K compilé dont le périmètre n'est pas l'intégralité de ses ressources la déclare pour chacune des langues traitées par le moteur (`protocole:langues/1` : fr, en), qu'elle y ait des faits ou non (une langue sans fait aurait sinon un repli D20 réputé exhaustif) :
        le K vertical, le K de la CI, tout extrait.
      - L'adaptateur historique et un K compilé sur les ressources intégrales ne la déclarent pas. Le repli D20 y reste
        celui d'un mot absent de toute ressource.
      - Un K qui ne la définit pas vaut `lexique_partiel` vide.
    - **Le traitement.** Sous `lexique_partiel(L)`, le repli `mot(L, W)` d'un mot sans `sens/4` est traité comme celui d'un
      mot retenu sans sens visible (point 9) :
      - en R1, il ajoute `sens_inventorie(O, W)` ;
      - une négation qui le touche est au plus possible par lecture.

      Le vérificateur recalcule `lexique_partiel/1`.
    - **Ce que ce point ne change pas.** Il ne change pas D20 pour un K intégral. La question plus générale, « le repli D20
      d'un mot absent de toute ressource est-il un inventaire clos ? », est remontée à la propriétaire. Elle touche D20,
      une décision de la propriétaire, et la directive du 06/12 sur la non-exhaustivité.
14. **La signature d'un K suit son contenu, pas seulement sa version (§ 1.1, § 3.4 b).** La revue de sûreté du moteur
    optimisé a montré qu'un K modifié sans changement de version gardait ses tables de session : un `etablie` au lieu
    d'un `etablie_sous_hypotheses` sur un K construit pour l'essai. Aucun K du dépôt n'était dans ce cas.
    - **La règle.** La signature d'un K, qui conditionne la validité de toute table de session, comprend sa version, ses
      `lexique_partiel/1` et la génération de modification de chaque prédicat défini dans son module. Un `assertz` ou un
      `retract` dans le module de K invalide donc ses tables, même à version égale.
    - **L'obligation qui en découle.** Un K ne tient dans son module aucun mémo rempli pendant les requêtes ; un tel mémo
      vit dans un module à part (pour `connaissances_k` : `connaissances_k_memo`). Sinon chaque requête changerait la
      signature et viderait les tables, sans erreur mais sans mise en commun.
    - **La limite.** Un K dont les règles lisent un autre module doit faire entrer l'état de ce module dans sa version.
      L'adaptateur historique le fait : il met la génération de K03 dans sa version.
    - **Les tables à clé non close.** Une table n'est lue ni écrite que pour une clé close : une clé à variable libre se
      calcule sans table.

## Lectures de l'orchestrateur sur la négation nue (07/12, après le banc `test_negation_nue_04`)

Le banc de la négation nue (une négation d'un type sans coréférence : « pas de lionne ») a été écrit d'après le contrat.
Cinq questions de lecture en sont sorties. Aucune ne change le contrat ; elles fixent sa lecture.

- **N1. Un individu nommé n'échappe pas à une négation nue.** « Elsa, une lionne ; pas de lionne » : la négation nue
  porte sur tout référent de sa classe (NOYAU.md, § 1.1), nommé ou non. La décision de la propriétaire du 06/12 (« un
  individu nommé ne ferme pas le domaine ; le monde reste ouvert par défaut ») dit qu'un nom ne clôt pas le domaine des
  individus. Elle ne dit pas qu'un individu nommé est soustrait à une négation que le texte énonce. Le texte est donc
  contradictoire sur Elsa, comme sur tout référent.
- **N2. La réfutation reste locale.** Le noyau réfute référent par référent (§ 4.4 de NOYAU.md, `refutation(Sigma, …)`) ;
  il ne rend pas de réfutation globale (σ vide) pour une requête à variable. La réfutation globale du langage de
  référence (`LANGAGE_REFERENCE.md`, § 3.13, D1) reste propre à ce langage. Les rapprocher serait un changement de
  contrat, non décidé.
- **N3. Le même mot polysémique, affirmé et nié, ne donne pas une négation certaine.** « un lion ; pas de lion », avec
  deux sens non reliés : le couple des deux sens distincts n'est pas relié, donc la négation n'est pas certaine (§ 3.3,
  « pour chaque couple (n, s) »). C'est la supervaluation de D30 : rien dans le texte n'établit que les deux occurrences
  ont le même sens. Le statut est `etablie_sous_hypotheses` avec `negation_autre_sens`, non `contradictoire`.
- **N4. INC-2 emploie la classe « certaine » du § 3.3.** « L'assertion de chaque occurrence, prise au sens S0, n'est pas
  niée de façon certaine » : « de façon certaine » est la classe certaine du § 3.3, appliquée au nœud S0. « un puma ;
  pas de félin » (félin exhaustif attesté) viole INC-2 au sens S0 du puma : le statut est `non_certifiee`.
- **N5. Le contenu de `Partiel` n'est pas normatif.** NOYAU.md, § 4.4 en donne le sens (« quels atomes ont un appui
  positif quelque part »), non le format. Il n'est pas testé et ne sert à aucune conclusion.

## Les inclusions d'un K en mode `complet` (décision de l'orchestrateur, 07/12)

Un K sans jugement (le K Iconclass) n'avait aucune inclusion : la règle de passage hyperonymie → inclusion y reste
`proposee`, et le compilateur n'en tirait rien. Or le § 1.2 permet à tout fait visible, `inclus/2` et `sous/2` compris, le
fondement `hypothese(…)`, et la directive du 06/12 veut qu'une connaissance incertaine devienne une hypothèse explicite.

- **I1. En mode `complet`, une inclusion issue d'une règle de passage est compilée** dès que la relation et la règle ne
  sont pas rejetées. Son fondement est la conjonction de leurs statuts : `attestee` si les deux sont attestées et non
  contestées ; `connaissance_contestee` si l'une est contestée ; `connaissance_non_attestee` sinon ; aucun fait si l'une
  est rejetée. La provenance cite la relation, et la règle quand elle n'est pas attestée.
- **I2. Le statut de la relation se calcule d'abord par la règle des faits à plusieurs relations du § 1.2**, puis se
  combine avec la règle. Une relation attestée et une autre rejetée pour le même pas donnent donc
  `connaissance_contestee`, même sous une règle proposée : la contradiction n'est pas perdue.
- **I3. Une inclusion hypothétique n'est jamais un pas certain** (§ 3.3) : elle ne relie rien pour une négation, ne
  fonde aucune exhaustivité, et ne mène à aucune conclusion inconditionnelle.
- **I4. En mode `attestees_seules`, rien ne change** : seules les inclusions à relation et règle attestées sont visibles.
- **I5. Le validateur de K le contrôle de façon indépendante** : en mode `complet`, une inclusion dont la règle ou la
  relation n'est pas attestée doit avoir un fondement hypothétique, sinon c'est une violation primaire.
- Un jugement d'essai (`fixture_*`) qui atteste la règle, comme dans la verticale, n'est pas une validation scientifique :
  ses conclusions restent marquées `usage(tests)`. Le K Iconclass n'en a aucun ; toutes ses conclusions qui passent par la
  hiérarchie sont donc conditionnelles.

## Arbitrage de la tranche 2 (orchestrateur, 14/12)

Les trois composants écrits indépendamment (moteur, référence et vérificateur, oracle) lisaient le § 6 différemment.
L'architecte formel a proposé un arbitrage point par point, avec des cas exécutés (attendus écrits avant l'exécution) ;
l'orchestrateur l'adopte. Le § 6, le § 5 (V6) et le § 8 sont réécrits en conséquence.
- **Deux défauts du texte touchaient la sûreté.**
  - **E1.** La prémisse d'un appui de nom n'était contestée de façon certaine que par un nom nié de même forme. K, par
    ses seuls faits certains (Jésus = Christ, désignations closes), ne pouvait donc pas la nier : « Jésus ; pas Christ »
    donnait `nom(x,[JESUS,BARABBAS])` conditionnelle, et inconditionnelle sous la lecture « chaque clé ». Correction :
    la prémisse est l'atome `nom(R,[C])` lu dans LT, nié par la règle de négation d'un nom (0.3, § 4.3 ; N4).
  - **E2.** En `attestees_seules`, une clôture de désignation par postulat gardait son effet après le retrait d'un
    membre non certain : le mode conservateur concluait plus fort que `complet`. Correction : INV-K4 s'étend aux
    désignations (application du point 10).
- **A. Une liste de clés est une disjonction (D24) :** `nom(X, Ks)` est exactement `ou` de ses clés (rédaction
  corrigée le même jour, voir « Arbitrage de la tranche 2, suite »). A et la correction E1 vont ensemble : A seule
  rendrait inconditionnelle une preuve dont la prémisse est niée. Le test D24 `paul_qui_n_est_pas_pierre` est conforme.
- **C. Candidats retenus :** fonction du seul contenu de l'hypothèse, jamais du lien cité (sinon une preuve contourne
  INC-5 par le choix de son lien). INC-6 par intersection des composantes d'alias. La variante plus permissive (« par
  la clé » n'engage aucun candidat) est écartée.
- **F. INV-K5 est une précondition**, contrôlée au chargement **et** par les moteurs à la première utilisation d'un K
  (erreur nommée), et par le vérificateur (raison `fondements`). La variante « chargement seulement » est écartée.
- **L. D26 :** les noms portés de l'une contre les candidats des noms **admissibles** de l'autre (0.3).
- **Formes** (chaînes, pas d'alias, I0, `meme`, témoin documentaire, rang de « par la clé ») : fixées au § 6.
- **K⁺** garde ses individus fictifs ; ses contre-exemples à nom ne valent que dans K⁺ (limite déclarée, § 8).
- **Source de `exhaustif(designe)` :** le canal est fixé (§ 6, relation déclarée ou postulat du K nommé, jamais
  l'importation). **Le choix d'une source en production revient à la propriétaire (P-1).** D'ici là, toute conclusion
  par nom d'un K compilé est conditionnelle ; les pertes observées sur le K vertical (HIERONYMUS, JEROME, PARIS, TOBIE ;
  JEROME contre JEROME DE PRAGUE) sont voulues et se gardent comme mesures.

## Arbitrage de la tranche 2, suite (orchestrateur, 14/12)

Les tests de spécification ont montré que la première rédaction de A restait contradictoire : une négation peut toucher
la clé cible par laquelle un appui atteint Cibles sans toucher sa prémisse (égalité de clés entre langues, couple relié
vers un autre individu). La liste concluait alors sans hypothèse là où la disjonction restait conditionnelle (cas
exécutés de l'architecte formel). Décisions, toutes de rédaction ou de sûreté (aucune n'est un arbitrage nouveau de la
propriétaire) :
- **A, corrigée.** `nom(X, Ks)` est exactement la disjonction de ses clés : un appui passe par une clé Kq, ses
  hypothèses s'écrivent avec `[Kq]`, et une négation qui touche Kq le rend conditionnel (ou ne certifie rien si elle la
  touche certainement). On perd seulement le raisonnement par cas entre clés, ce qui est prudent.
- **INC-6 étendue (sûreté).** Deux classes que la preuve tient pour distinctes et que K, par des désignations closes,
  fait désigner un même individu, donnaient `etablie` : INC-6 ne voyait que les suppositions. Elle porte désormais sur
  tous les appuis de nom et sur toute contrainte `distincts`. L'autre option (une « identité documentaire » qui
  réfuterait `distincts`) changerait le tableau des contraintes de 0.3 : écartée. Écart à 0.3 sous
  `individus(convention_cle)` à déclarer par les comparaisons. INC-6 n'est pas un lemme : un nom possiblement contesté
  certifie sans être admissible (D50).
- **Précisions.** La distinction documentaire exige des désignations certainement exhaustives, non vides, aux `designe`
  certains. « Par la clé » est exclu dès qu'une des deux désignations est certainement exhaustive, vide ou non. Une
  désignation proposée sur une chaîne citée donne `connaissance(designe(…))` en plus de `designation_supposee` quand
  celle-ci est due ; une exhaustivité proposée compte comme absente. Dans `distinction_supposee(X, Y, N1, N2)`, N1 et N2
  sont les listes triées des clés des noms affirmés, de porteur présent et non contestés de chaque classe (forme de 0.3).
- **INC-5 étendue (sûreté).** Les tests de spécification l'ont confirmé : deux appuis de nom d'une même classe dont des
  désignations closes visent deux individus sans lien donnaient `etablie` (INC-5 ne voyait que les suppositions). INC-5
  porte désormais, comme INC-6, sur tous les appuis de nom : une telle preuve est incompatible (`non_certifiee` si elle
  est la seule).

## Tranche 2 après la revue sémantique (orchestrateur, 14/12)

La revue ciblée de la tranche 2 ne trouve aucune conclusion inconditionnelle à tort. Elle relève trois défauts et un
doute. Ces décisions sont de rédaction ou de sûreté. Le seul point qui relève de la propriétaire est P-1, précisé plus bas.
- **B1, identifiabilité des postulats (§ 7, sûreté).** `qualification.postulats` liste **tous** les postulats dont
  dépend une preuve du code. Cela vaut pour ceux de ses liens d'appui, mais aussi pour ceux dont dépend chacune de ses
  contraintes : pour une distinction documentaire, les désignations closes, leur exhaustivité, les `designe` et les
  alias certains qui la fondent. Il en va de même pour `connaissances_non_attestees` et `connaissances_contestees`. Une
  conclusion `etablie` par une clôture postulée est donc toujours identifiable. Le contre-exemple de la revue est
  `et([type(x,homme), type(y,homme), distincts(x,y)])` sous `individus(convention_cle)` : la conclusion était `etablie`
  sans `'convention:cle_individu'` dans la qualification.
- **B3, écart déclaré à 0.3 (§ 8).** Sous `individus(convention_cle)`, la distinction documentaire se calcule aux alias
  certains près (§ 6), alors que 0.3 ne regardait que la paire documentée. Une requête que 0.3 rendait
  `etablie_sous_hypotheses` par `distinction_supposee` peut donc être `etablie`. Cet écart est sûr : la différence se
  transmet à tout alias certain, et INV-K5 garantit la cohérence des classes d'alias. Il s'ajoute à INC-3, INC-5 et
  INC-6 étendues dans la liste des écarts déclarés des comparaisons avec 0.3.
- **B4, INC-4 étendue aux connaissances de la tranche 2 (sûreté, garantie « pas d'hypothèses incompatibles »).**
  On tient pour certains les faits des hypothèses `connaissance(…)` d'une preuve. K doit alors rester conforme à
  INV-K5. En particulier, aucun alias supposé ne relie deux classes que K tient pour distinctes de façon certaine, et
  rien de plus. La clause d'abord écrite ici, « aucune désignation supposée ne contredit une désignation close », est
  retirée. Elle n'avait pas de contenu formel distinct : INC-5 et INC-6 étendues retirent déjà les preuves où une
  désignation supposée heurte des désignations closes, et INV-X2 impose que la liste close égale l'inventaire compilé.
  Sinon, la preuve est incompatible au titre d'INC-4 ;
  elle est `non_certifiee` si elle est la seule. Exemple de la revue : un alias ABEL vers CAÏN seulement proposé, alors
  que K atteste `distincts` entre les deux. La preuve restait `etablie_sous_hypotheses`.
- **B5, INC-5 et un alias que K réfute (orchestrateur, 14/12, après la revue finale ; option (b')).** Dans INC-5, un
  couple de candidats (I1, I2) n'est « relié » que s'il est dans une même composante d'alias quelconques **et** si les
  classes d'alias certains de I1 et de I2 ne sont reliées par aucun `distincts` certain. Contre-exemple de la revue :
  DAVID clos sur i_david, `distincts(i_david, i_goliath)` attesté ; l'ajout d'un `alias(i_david, i_goliath)` seulement
  proposé faisait passer « David, Goliath » (une entité) de `non_certifiee` à `etablie_sous_hypotheses` : un fait que K
  réfute de façon certaine rendait certifiable ce que son absence ne rendait pas. Avec B5, les deux K donnent
  `non_certifiee`.
  - B5 ne fait que retirer des preuves (INC-5 plus stricte) : changement monotone et sûr.
  - Limite déclarée : un conflit sur un nœud **intermédiaire** du chemin d'alias n'est pas regardé. La lecture exacte
    (« il existe un chemin dont la promotion laisse K conforme à INV-K5 ») revient à chercher un chemin qui évite des
    paires interdites, problème NP-complet ; la règle par paire en est une approximation, plus permissive que la
    lecture exacte, plus stricte que la lettre antérieure.
  - INC-6 garde les alias quelconques : son excès de prudence (une preuve écartée à cause d'un alias que K réfute) est
    une limite déclarée. L'appliquer aussi à INC-6 (option (b)) rendrait des preuves : à décider plus tard, sur mesure.
  - **Limite déclarée le 19/12 (réserve de F-0 ; étude `docs/mesures/ETUDE_B5_F2L1_1912.md`) : INC-6 n'est pas monotone par
    rapport aux arêtes d'alias de K.** Un alias non certain que K réfute (extrémités certainement distinctes) peut **lever**
    INC-6 en agrandissant une composante, même par un conflit direct isolé : la conclusion passe de `non_certifiee` (K sans
    l'alias) à `etablie` sans hypothèse (K avec l'alias). Témoin `inc6_direct` : ABEL clos sur {i_a, i_p}, CAIN clos sur
    {i_a, i_q}, SETH clos sur {i_a}, `distincts(i_p, i_q)` attesté, `alias(i_p, i_q)` proposé ; texte : e1 « abel » et « cain »,
    e2 « seth », `distinct(e1, e2)`. Noyau, interpréteur de référence, vérificateur et O1 rendent `etablie` ; l'ensemble des
    mondes admissibles est **vide** (texte et K incompatibles) : la conclusion n'est vraie que par vacuité, ce qu'INC-6
    étendue devait empêcher. S-1 n'est pas violé (toute combinaison sans hypothèse est S-vraie sous Π_tous dans le fragment
    d'O2 : INC-5 et INC-6 sont des gardes de prudence, non des conditions de S-1). La proposition F2-P1 (i)-(ii) de la
    spécification de la campagne A est donc **fausse** ; F2-P1 (iv) (INC-5 sous un conflit direct isolé) tient. La limite B5
    (nœud intermédiaire) et ce déblocage d'INC-6 sont détectés par preuve par le critère C_E de l'étude (polynomial, lu dans
    la preuve et K). Leur traitement (exploitabilité) est une question pour la propriétaire (QB5-1, QB5-2).
  - **Garde C_E en sortie (décision de la propriétaire du 20/12, registre de décisions, section XIV ; `oedipamaas/socle/alias_refutes.pl`).** La
    garde couvre le déblocage d'INC-6 **par une arête réfutée** (un fait `alias(A, B)` non certain dont les extrémités sont certainement
    distinctes), et la limite B5 passant par une telle arête, **pour les conclusions établies sans hypothèse** : un code `etabli` dont toutes
    les preuves rendues sont acceptées sous K et rejetées, pour la seule raison `incompatibilites`, sous K⁻ (K privé de ses alias réfutés)
    est `exploitable: false`, raison « alias réfuté : ... » (`docs/USAGES_SORTIE.md`). C'est une qualification de sortie : **aucun
    changement du noyau** (satisfaction, certification, INC-5, INC-6, B5, F-26) ; le vérificateur indépendant rejoue la preuve sous K⁻,
    sans quatrième écriture d'INC-5 ni d'INC-6. **Formes non couvertes, déclarées** (revue sémantique du 20/12, cas exécutés ; mesurées par la
    famille F8i du générateur, amendement de la campagne A, version 2) :
    - **X1, le chemin réfuté sans arête réfutée** (p ~ m ~ q, `distincts(p, q)`, aucune arête réfutée : K = K⁻) : il touche INC-5 (la limite
      B5) **et** INC-6 ; il lève INC-6 et donne `etablie`, exploitable, jusqu'à une conclusion à vérité vide (O2 : aucun monde admissible),
      sans que la garde, ni C_E, C_X, C_C ni INC-6 « par arête » (outil `outils/diagnostic_b5`) le voient : seule la colonne
      `inc6_composante_contaminee` de l'outil (diagnostic, sur-approximante) le signale ;
    - **X2, un chemin réfuté resté dans K⁻ à côté d'une arête réfutée** (K ≠ K⁻) : une preuve acceptée sous K⁻ peut encore dépendre du chemin
      réfuté ; la garde y lit une preuve « indépendante » et le code reste exploitable ;
    - les conclusions sous hypothèses (lot 2 : diagnostic seulement, les garanties de l'étude B5 ne s'y étendent pas) ;
    - l'absence d'une preuve indépendante non rendue (le critère dit « non observée », non « absente »).
    Étendre la garde en production à X1 et X2 (par un critère sur-approximé, de composante) relève d'une **décision de la propriétaire**
    (soumise ; registre, section XIV) : aucun agent ne la prend.
  - Traiter le conflit dans K (refuser ou reclasser un alias non certain qui contredit un `distincts` certain, option
    (c)) touche la politique de K : question pour la propriétaire, au bilan numéroté.
- **B2, critères des comparaisons (tests/test_oracle.py).**
  - (A) Régression 0.3 sous `individus(convention_cle)` : chaque désaccord doit appartenir à une famille déclarée
    **avant** l'exécution (INC-3 ; INC-5 et INC-6 étendues ; distinction aux alias certains près, B3). Il doit aussi
    être recoupé par l'oracle de la tranche 2 sur la vue complète (statuts, σ, hypothèses), avec une traduction fidèle
    de K (`sens`, `sous` compris). Un cas non classé ou non recoupé fait échouer le test.
  - (B) En mode `aucun`, les moteurs sont comparés à l'oracle de la tranche 2, avec 0 divergence exigée. On contrôle en
    plus l'invariant du § 8 : aucune preuve sans hypothèse ne cite un appui de nom.
  - La comparaison du mode `aucun` avec 0.3 reste une **mesure** gardée (668 désaccords le 14/12), jamais un critère.
    Le critère « 0 désaccord avec 0.3 en mode `aucun` » contredisait le § 8.
- **P-1 précisé (propriétaire).** La question : un postulat peut-il clore une désignation ?
  - (a) Oui, comme fait certain. La conclusion est `etablie`, et elle est identifiable par la qualification (B1).
  - (b) Non : une clôture postulée vaut absence, ce qui donne `designation_supposee`.
  - (c) Oui en `complet`, mais la clôture postulée est invisible en `attestees_seules`, ce qui change le § 1.4 pour
    les désignations.
  Le code applique (a), conformément au § 1.2. La question est sans effet sur les données tant qu'aucune source de
  clôture n'est déclarée. La convention `cle_individu` ne sert qu'aux comparaisons.

## 0. Écarts à des textes existants, et pourquoi

- **E1. `K:sens/3` devient `K:sens/4` (langue), et les inventaires sont par (langue, catégorie, mot)** (P4). Cela
  remplace SPECIFICATION_K § 7.1, règles 2 et 5 (« l'union de toutes les langues »), **y compris en mode
  `attestees_seules`** : « chair » (fr, la viande) ne rend plus « chair » (en) polysémique, ni retenu.
- **E2. La lexicalisation sort de `K:sous/2`.** En 0.3, un chemin positif finit par un pas « sens → lemme » ; un lemme
  est un atome sans langue, si bien que le sens français de « coin » (l'angle) atteint le type anglais `coin` (la
  pièce). En 0.4, le dernier nœud d'un chemin appartient aux nœuds du type demandé, lus dans la langue de la requête
  (§ 3.1). Même résultat en 0.3 dans une seule langue ; les K de test doivent être adaptés (§ 8).
- **E3. Les « sens conceptuels » ne se reconnaissent plus à `integer/1`.** NOYAU § 2 (« les entiers que K lui donne »)
  est faux pour un K dont les concepts sont des atomes (`'aat:…'`, `connaissances_k.pl`). Contre-exemple exécuté sur
  0.3 (`essais/k_atomes.pl`) : `sens(n,w,1)`, `sens(n,w,'aat:9')`, `sous(1,t)`, `sous('aat:9',autre)` ; « un w » donne
  `etablie` pour `type(x,t)` (D30 demande `sens_suppose`) et `inconnue` pour `type(x,autre)`. En 0.4 c'est K qui
  déclare ses nœuds (`K:concept/1`), et `sens/4` ne rend jamais le mot lui-même : le repli D20 est fait par le noyau,
  dans la langue (`mot(L, W)`).
- **E4. Les hypothèses s'écrivent `hyp(Nature, Contenu)`** (forme proposée par INTERPRETATIONS § 5.5), et les
  négations portent la langue de leur type : `negation_autre_sens(L, Atome)`.
- **E5. SPECIFICATION_K se contredit** sur la nature d'une relation contestée : `connaissance_contestee` au § 3.3 (validé
  le 29/11), `connaissance_non_attestee` au tableau du § 3.4. Ce contrat suit le § 3.3 (P2 nomme les deux natures) ;
  le tableau du § 3.4 est à corriger.
- **E6. La certitude D30 exige désormais une exhaustivité certaine** (P5) : 0.3 la supposait en silence. Sans
  déclaration, un lien positif devient conditionnel (`sens_inventorie`) et une négation n'est que possible.
- **E7. La limite déclarée « les `negation_autre_sens` ne sont pas confrontées entre elles »** (NOYAU § 2) est
  levée pour une même occurrence niée (INC-3, G4). Certaines conclusions conditionnelles de 0.3 deviennent
  `non_certifiee`.
- **E8 (tranche 2). Les alias et distinctions passent des clés aux identifiants d'individus**, et `nom(X, Clés)`
  devient un atome d'**identité** (« X est un individu que désignent ces clés ») : une égalité de clés ne donne plus
  qu'une hypothèse de désignation (P6, P7). Conséquence : sans individus dans K, toutes les conclusions par nom
  deviennent conditionnelles (question Q2).
- Non repris ici : les autres propositions étiquetées « NOYAU 0.4 » (D41, signe de NC, raisonnement par cas,
  supervaluation par points). D20 reste valide, mais seulement à l'intérieur d'une langue.

## 1. L'interface K 0.4

### 1.1 Primitives (tranche 1)

| Primitive | Sens |
|---|---|
| `K:sens(L, Cat, Mot, N)` | dans la langue L, le mot Mot (catégorie `n`,`v`,`a`,`r`) a pour sens le nœud N ; K calcule lui-même la clé de recherche de Mot |
| `K:retenu(L, Cat, Mot)` | dans la langue L, des sens de Mot existent dans les ressources mais ne sont pas visibles dans ce mode (point 9) ; vide en `complet` et pour l'adaptateur historique (un K qui ne la définit pas vaut vide) |
| `K:lexique_partiel(L)` | dans la langue L, un mot sans `sens/4` peut avoir des sens hors du périmètre de K (point 13) ; déclarée, par un K compilé dont le périmètre n'est pas l'intégralité de ses ressources (`config(perimetre_restreint, true)`), pour chaque langue que le noyau traite (`protocole:langues/1`), qu'elle ait ou non des faits dans K, jamais pour une autre (INV-K6) ; vide pour l'adaptateur historique et un K intégral (un K qui ne la définit pas vaut vide) |
| `K:concept(N)` | N est un nœud de la hiérarchie (identifiant de concept, ou sens ouvert `ouvert(Id)`) |
| `K:sous(A, B)` | un pas vers un nœud plus général, utilisable par un lien positif ; jamais une lexicalisation |
| `K:inclus(A, B)` | un pas d'inclusion sémantique ; `inclus(A,B) ⇒ sous(A,B)` |
| `K:exhaustif(sens(L, Cat, Mot))` | l'inventaire `{N : sens(L,Cat,Mot,N)}` est complet |
| `K:fondement(Fait, Fondement)` | le fondement d'un fait visible (§ 1.2) |
| `K:perimetre(P)`, `K:version(V)` | le périmètre du K nommé ; la version (mode, périmètre et empreinte compris) |
| `K:cle_de_nom/2`, `K:alias/2`, `K:distincts_documentes/3` | **inchangés en tranche 1** (sur des clés, attestés seulement) ; remplacés en tranche 2 (§ 6) |

Un **fait** est l'un des termes `sens(L,Cat,Mot,N)`, `sous(A,B)`, `inclus(A,B)`, `exhaustif(I)`, et en tranche 2
`designe(L,Cle,I)`, `alias(I1,I2)`, `distincts(I1,I2,Src)`. **Un pas (A,B) se nomme `inclus(A,B)` si `K:inclus(A,B)`,
sinon `sous(A,B)`.**

### 1.2 `K:fondement/2`

`K:fondement(Fait, F)`, pour tout fait visible, a **exactement une** solution, F étant l'un de :
- `attestee(Provenance)` : relation de statut effectif `attestée`, non contestée, sur jugements recevables (INV-Q1) ;
- `postulat(IdPostulat, Provenance)` : postulat de référence déclaré par le K nommé (SPECIFICATION_K § 2.5) ;
- `hypothese(Nature, Provenance, conditions(Langue, Perimetre))`, `Nature ∈ {connaissance_non_attestee,
  connaissance_contestee}` ; pour une contestée, `Provenance` cite les jugements qui se contredisent.

Un fait est **certain** si son fondement est `attestee/1` ou `postulat/2`. Un fait porté par plusieurs relations : 
`attestee` si l'une l'atteste et qu'aucune n'est contestée ou rejetée ; `connaissance_contestee` si l'une est contestée,
ou si l'une est attestée et une autre rejetée ; `connaissance_non_attestee` sinon ; invisible si toutes sont rejetées.
`Langue` est celle du fait (`sens`, `designe`, `exhaustif`) ou `toutes` ; `Perimetre` est celui de `K:perimetre/1`.
`Provenance` est un terme clos que K définit et que le noyau recopie sans l'interpréter. Un fait sans fondement, ou à
deux fondements, est une **erreur** `fondement_absent(Fait)` / `fondement_multiple(Fait)`, jamais un repli.

### 1.3 L'exhaustivité, fait justifié (P5)

Un fait `exhaustif(sens(L,Cat,Mot))` n'est compilé que d'une source déclarée : une relation d'espèce nouvelle
`exhaustivite` (arguments : langue, catégorie, clé, **liste des sens déclarés**) jugée comme toute relation (§ 3 de
SPECIFICATION_K), ou un postulat du K nommé. Jamais de l'importation d'une ressource. Invariants vérifiés au chargement :
- **INV-X1** : un `exhaustif` de fondement `attestee` n'a que des membres `attestee` ;
- **INV-X2** : la liste déclarée égale l'inventaire compilé ; sinon le fait n'est pas compilé (violation rapportée) ;
- **INV-K1** : `fondement/2` est total et fonctionnel sur les faits visibles ;
- **INV-K2** : `inclus(A,B) ⇒ sous(A,B)` ;
- **INV-K3** : aucun atome n'est à la fois un nœud (`concept/1`) et un mot qui a des sens dans une langue ;
- **INV-K4** : un mot retenu (`retenu/3`) n'a aucun `exhaustif/1`, et ses `sens/4` visibles sont tous certains (point 10).

### 1.4 Ce que compilent les modes, et l'adaptateur historique

- **`attestees_seules`** (gardé, mode conservateur de référence, P8) : seuls les faits certains sont visibles ; un
  (langue, catégorie, clé) dont un sens est non attesté, contesté ou ouvert est un mot retenu, **par langue** (E1) :
  il ne garde que ses `sens/4` certains, n'a aucun `exhaustif` et est déclaré `retenu/3` (points 9 et 10 ; d'abord :
  « n'a aucun `sens/4` »). `fondement/2` ne rend jamais `hypothese/3`. Une preuve faite avec lui n'a donc aucune hypothèse de
  connaissance (un test le vérifie).
- **`complet`** (nouveau) : toutes les relations non rejetées sont visibles, avec leur fondement. Un sens ouvert
  (SPECIFICATION_K § 7.1 : une entrée sans lexicalisation non rejetée) est le nœud `ouvert(Id)`, sans aucun pas : il
  n'atteint rien, mais il compte dans l'inventaire. Le rejet n'est compilé que comme trace.
- **L'adaptateur du K historique** (`oedipamaas/k/adaptateur_historique.pl`, nouveau ; les fichiers
  `connaissances_{commun,en,fr}.pl` restent figés) : `sens(en,…)` = les synsets (entiers) de WordNet, fondement
  `attestee(prov(wordnet30, synset))` ; `sens(fr,…)` = les synsets de WOLF, `hypothese(connaissance_non_attestee,
  prov(wolf, omw_1_4), conditions(fr, historique))` ; `sous`/`inclus` = `hyp` (`attestee`) et `ins`
  (`postulat('historique:instance_vaut_inclusion', …)`) ; `concept(N) :- integer(N)` ; aucun `exhaustif`. Deux options,
  pour la comparaison avec 0.3 seulement, que `K:version/1` affiche : `exhaustivite(convention_d30)` (chaque inventaire
  non vide déclaré exhaustif par le postulat `'convention:d30_inventaire_clos'`) et `wolf(convention_d30)` (les sens de
  WOLF fondés par le postulat `'convention:d30_wolf'`). **Avec les deux options, et une seule langue, 0.4 doit rendre la
  vue de 0.3, à la forme des hypothèses près, sauf dans les cas INC-3** (test de régression ; tout autre écart est un
  défaut, ou un écart à déclarer).

## 2. Les hypothèses : liste fermée des natures, et incompatibilités

| Contenu (dans `hyp(Nature, Contenu)`) | Nature | Quand (§ 3) |
|---|---|---|
| `sens_suppose(O, W, T)` | `lecture_sens` | R2 : un sens de W n'atteint pas T |
| `negation_autre_sens(L, A)` | `lecture_sens` | une négation de A possible par lecture |
| `sens_inventorie(O, W)` | `inventaire_non_exhaustif` | R1 sans exhaustivité déclarée de W |
| `connaissance(Fait, Provenance, Conditions)` | `connaissance_non_attestee` / `connaissance_contestee` (celle de `K:fondement`) | un fait non certain d'un lien cité |
| `negation_non_etablie(L, A, Faits)` | `connaissance_contestee` si l'un des `Faits` l'est, sinon `connaissance_non_attestee` | une négation de A possible par connaissance seulement |
| `distinction_supposee(X, Y, N1, N2)` | `identite` | 0.3, inchangé |
| `designation_supposee(O, Cle, Cles)` | `designation` | tranche 2 (§ 6) |
| `negation_autre_designation(A)` | `designation` | tranche 2 (§ 6) |

O est l'assertion de l'appui (l'occurrence), W son mot (langue LT), T le type demandé (langue LQ, ou nœud).

**Incompatibilités** (liste fermée ; aucune preuve ne réunit des hypothèses incompatibles, G4) :
- **INC-1** (une occurrence, un sens) : tous les liens cités d'une même occurrence ont le même sens témoin S0 (§ 3.2) ;
- **INC-2** (lecture niée) : l'assertion de chaque occurrence, prise au sens S0 (`au_sens/3` de 0.3), n'est pas niée de
  façon certaine ;
- **INC-3** : `negation_autre_sens(L1,A1)` et `negation_autre_sens(L2,A2)` sont incompatibles s'il existe une négation N
  qui touche les deux, dont l'inventaire du mot est certainement exhaustif, et dont chaque sens s inclut (par des pas
  quelconques) tous les nœuds du type de A1 ou tous ceux du type de A2 ;
- **INC-4** (connaissance supposée vraie) : en tenant pour certains les faits des hypothèses `connaissance(…)` de la
  preuve, aucune prémisse citée (atome, assertion avec son mot, existence d'un porteur, événement d'un rôle) ne devient
  niée de façon certaine, et aucune `negation_non_etablie` de la preuve ne trouve de couple relié (§ 3.3) ; en tranche 2
  (B4), K ainsi promu reste conforme à INV-K5 : aucun `distincts` certain n'a ses deux extrémités reliées par des alias
  certains ou supposés par la preuve ;
- INC-5, INC-6 : tranche 2 (§ 6).

## 3. Satisfaction et certification (tranche 1)

### 3.1 Langues et nœuds

`satisfaire(K, G, Q, Opts, R)` : LT est la langue de `doc(LT, _)` du graphe ; LQ est donnée par l'option obligatoire
`langue_requete(LQ)` (absente : erreur `options_invalides`). Une variable de type T d'un atome se lit dans la langue de
l'atome : LQ pour un atome de la requête, LT pour une assertion reformée avec son propre mot ou au sens (`base/3`,
`au_sens/3`, existence).
- `Sens(L, Cat, W)` = `{N : K:sens(L,Cat,W,N)}` s'il est non vide, sinon `{mot(L, W)}` (D20, dans la langue) ;
- `Noeuds(L, Cat, T)` = `{T}` si `K:concept(T)` ; sinon `Sens(L, Cat, T)`.
Un chemin `[S0,…,Sn]` : S0 ∈ Sens(LT,Cat,W), pas `K:sous`, Sn ∈ Noeuds(LQ,Cat,T), sans répétition. Ses **faits** : les
pas (nommés au § 1.1), `sens(LT,Cat,W,S0)` et `sens(LQ,Cat,T,Sn)` quand ce sont des faits de K. Un nœud `mot(L,W)` n'a
aucun fait. Le **chemin canonique** de S0 vers T est le plus petit dans l'ordre (nombre de faits non certains,
longueur, ordre standard de la liste des nœuds) : une recherche de Dijkstra sur ces étiquettes le trouve (l'ordre est
préservé par prolongement) ; les deux moteurs et l'oracle doivent rendre ce même chemin.

### 3.2 Un lien positif et ses hypothèses (G1, G2)

Pour un appui d'occurrence O, de mot W, vers le type T :
- **R1 (couverture)** : chaque s ∈ Sens(LT,Cat,W) a un chemin vers T. Le lien est `couverture(W, S0, Chemins)`, un
  chemin par sens (dans l'ordre standard des sens), dont celui de S0. Hypothèses : `connaissance(…)` pour chaque fait
  non certain de **chacun** des chemins cités ; plus, si W n'est pas un repli `mot/2` : rien si
  `exhaustif(sens(LT,Cat,W))` est certain, `connaissance(exhaustif(…), …)` s'il existe sans être certain,
  `sens_inventorie(O, W)` s'il n'existe pas.
- **R2 (lecture supposée)** : sinon. Le lien est `chemin(W, [S0,…,Sn])` ; hypothèses : `sens_suppose(O, W, T)` et
  `connaissance(…)` pour chaque fait non certain du chemin cité.
- Dans les deux cas, le **sens témoin** S0 d'une occurrence est le même pour tous ses liens d'une preuve (INC-1). Les
  candidats d'un atome sont les couples (appui, S0), avec leurs chemins canoniques, rangés comme en 0.3 (nombre
  d'hypothèses, puis ordre standard de (Hypothèses, Appui)).
- Conséquence vérifiable : une preuve sans hypothèse de connaissance n'emploie que des faits certains (G1) ; un fait
  non certain sur un chemin cité laisse toujours son hypothèse, où qu'il soit dans la chaîne (G2).

### 3.3 La négation à travers une connaissance incertaine (G1, G3)

Pour une assertion niée N de mot W' (langue LT), qui touche l'atome A de type T (langue L_A), au sens du § 1.1 de 0.3 :
- **certaine** si : T est un nœud, ou `exhaustif(sens(L_A,Cat,T))` est certain (ou T est un repli `mot/2`) ; idem pour
  W' ; chaque fait `sens` de Noeuds(L_A,Cat,T) et de Sens(LT,Cat,W') est certain ; et pour **chaque** couple (n, s) de
  Noeuds × Sens, n atteint s par des pas `inclus` **certains** (ou n = s). Seule une négation certaine est un appui
  négatif (valeur de Belnap, réfutation, contradiction, prémisse contestée, B3).
- **possible par lecture** si elle n'est pas certaine et qu'un couple (n, s) est relié par des pas `inclus` certains,
  ses faits de sens (quand ce sont des faits de K) étant certains : hypothèse `negation_autre_sens(L_A, A)` sur toute conclusion positive qu'elle
  touche (l'atome, l'assertion citée avec son mot, l'existence d'un porteur, l'événement d'un rôle), comme en 0.3.
- **possible par connaissance seulement** si aucun couple n'est relié ainsi mais qu'un couple l'est par des faits
  quelconques : hypothèse `negation_non_etablie(L_A, A, Faits)`, où `Faits` est l'ensemble trié des faits non certains φ
  tels qu'un couple (n, s) soit relié par un chemin passant par φ (calcul par accessibilité, indépendant du chemin).
- Une négation possible ne réfute rien, ne contredit rien, n'ôte aucune prémisse et ne retire aucune lecture : G3.

### 3.4 Statuts, valeur, interruption

- **Le tableau des statuts (§ 4.4) ne change pas.** `etablie` = une solution certifiable sans **aucune** hypothèse,
  connaissance comprise ; une hypothèse de connaissance donne `etablie_sous_hypotheses`. La valeur de Belnap compte
  tout lien positif (quels que soient ses fondements) et les seules négations certaines : elle dit ce que le graphe
  atteste relativement à K ; la certification dit sous quelles hypothèses.
- **Le délai doux** (P9, fait en parallèle) : 0.4 n'ajoute que ceci. (a) K ne rattrape aucune exception
  (`time_limit_exceeded` traverse `sens/4`, `fondement/2`, `exhaustif/1`) ; (b) les tables d'accessibilité et de chemins
  canoniques, indexées par (K, relation, langue, classe de certitude), ne sont jamais réutilisées incomplètes après une
  interruption (un test interrompt puis recalcule et compare) ; (c) un calcul interrompu ne rend `etablie` que pour une
  solution sans hypothèse, entièrement certifiée, et jamais `etablie_sous_hypotheses` (D32) ; (d) le vérificateur n'est
  jamais interrompu par le délai doux.
- **La condition nécessaire compilée** (INV-NEC, décision de la propriétaire du 15/12 ; `docs/FONDEMENTS_SEMANTIQUES.md`,
  § 2.8 ; `docs/INTEGRATION_NOYAU.md`, § 8). Le noyau calcule Q_n comme toute requête, avec le même tableau de statuts.
  Un statut `ecartee` de Q_n écarte des substitutions de Q_n, pour ces référents ; il ne dit rien de la notation. Aucun
  statut de code n'est calculé à partir de Q_n, et sa non-satisfaction ne retire la notation ni de l'examen, ni des codes.

## 4. La preuve 0.4

```
preuve(Id, [noyau('noyau 0.4'), connaissances(Vk), graphe(H), langues(LT, LQ)], Regime, Sigma, Justifications, Hypotheses)
  Appui       appui(Assertion, Entite, Passage, Lien)
  Lien        couverture(W, S0, [Chemin, …]) | chemin(W, Chemin) | egal | cle(C) | alias(C, Ca)    (tranche 1)
              | designation(C, I0, [Chaine, …]) | designation_chaine(C, Chaine) | designation_par_cle(C)    (tranche 2)
  Contrainte  comme en 0.3 ; en tranche 2, contrainte(documentaire(I1, I2, Source, Cles1, Cles2)) porte sur des identifiants
  Hypotheses  [hyp(Nature, Contenu), …]   triées, sans doublon ; vide pour une preuve sans hypothèse
```

## 5. Le vérificateur (G5)

`verificateur:verifier(K, G, Q, LQ, P, Verdict)` (la langue de la requête est un argument : il ne la lit pas dans la
preuve). Il garde les contrôles 1 à 9 de 0.3 et **n'accepte qu'après avoir établi** :
- **V1 forme** : chaque hypothèse est `hyp(Nature, Contenu)`, de nature dans la liste fermée et égale à celle que
  dicte le contenu (§ 2 ; pour `connaissance/3`, celle de `K:fondement`) ;
- **V2 versions** : `noyau('noyau 0.4')`, `K:version`, l'empreinte, `langues(LT, LQ)` avec LT = langue de `doc/2` et LQ
  l'argument ;
- **V3 liens** : chaque chemin cité est valide contre K (§ 3.1) ; pour `nom(X, Ks)` (tranche 2), le lien est valable
  s'il existe une clé Kq de Ks pour laquelle le lien, Cibles = Dom(LQ, Kq) et les hypothèses (V5) conviennent exactement ; une `couverture` a exactement un chemin par sens de
  Sens(LT,Cat,W) recalculé, dont un qui part de S0 ; `couverture` si chaque sens a un chemin (recalculé), `chemin`
  sinon ;
- **V4 fondements** : pour chaque fait de chaque chemin cité, et pour `exhaustif`, `K:fondement` a une solution
  unique ; s'il est `hypothese(Nat, Prov, Cond)`, la preuve contient `hyp(Nat, connaissance(Fait, Prov, Cond))` à
  l'identique, et `Cond` a la langue du fait et `K:perimetre` ;
- **V5 hypothèses exactes** : l'ensemble des hypothèses est **égal** à celui que demandent les liens cités (R1/R2), les
  négations possibles recalculées (§ 3.3) et les contraintes : aucune manquante, aucune en trop (G2) ;
- **V6 incompatibilités** : INC-1 à INC-4 (et INC-5, INC-6 en tranche 2) recalculées. INC-5 et INC-6 se recalculent sur les hypothèses de la preuve et sur K (Ret, § 6), sans regarder les liens cités.
Chaque incompatibilité violée donne la raison `incompatibilites`, même quand un autre contrôle échoue aussi. ;
- **V7** : les négations « certaines » du contrôle 8 de 0.3 sont celles du § 3.3.
Raisons de rejet ajoutées (noms des contrôles) : `langues`, `fondements`, `liens`, `hypotheses`, `incompatibilites`.
**Banc de mutations, en plus de 0.3** (chacune rejetée) : hypothèse de connaissance retirée, au début, au milieu ou à la
fin d'une chaîne ; nature changée (`non_attestee` ↔ `contestee`, ou en `lecture_sens`) ; provenance ou conditions
changées ; `sens_inventorie` retiré ; un pas non certain remplacé par un pas inventé ; un chemin retiré d'une
couverture ; une couverture réécrite en `chemin` + `sens_suppose` ; deux S0 pour une occurrence ; deux
`negation_autre_sens` incompatibles ; un fait d'une autre langue ; `langues/2` changée ; une preuve de K `complet`
présentée avec K `attestees_seules`.

## 6. Tranche 2 : individus et noms propres

**Primitives** (elles remplacent `alias/2` et `distincts_documentes/3` sur des clés) :
`K:cle_de_nom(Nom, Cle)` (recherche de candidats seulement) ; `K:designe(L, Cle, I)` (dans L, Cle est un nom de
l'individu I) ; `K:alias(I1, I2)` (deux identifiants d'un même individu ; clos par le noyau, D33) ;
`K:distincts(I1, I2, Source)` ; `K:exhaustif(designe(L, Cle))` ; chacun avec son fondement. Le compilateur tire
`designe` de `individu(Id, Source, Noms)` (pour chaque langue du K nommé, faute de langue du nom), et `alias`/
`distincts` de `relation_individus/5`, **sans plus filtrer par clé ambiguë** (`cle_ambigue_k` devient un rapport).
Invariant **INV-K5** : aucun alias certain entre deux individus certainement distincts.

**`nom(X, Ks)` est un atome d'identité.** Pour l'assertion `nom(A, E, Nom, P)` de la classe σ(X), C = cle_de_nom(Nom) :
Une liste de clés est une disjonction (D24) : `nom(X, [K1, …, Kn])` a la valeur, les appuis, le statut et les
hypothèses de `ou([nom(X, [K1]), …, nom(X, [Kn])])`. Les règles qui suivent valent donc pour **une** clé Kq de Ks :
Cibles = Dom(LQ, Kq), et les hypothèses s'écrivent avec `[Kq]` (`designation_supposee(A, C, [Kq])`,
`negation_autre_designation(nom(R, [Kq]))`). Un appui de `nom(X, Ks)` est un appui de `nom(X, [Kq])` pour une clé Kq de
Ks. Les candidats de toutes les clés sont rangés ensemble (§ 3.2).
Dom = `{I : designe(LT,C,I)}` ; Cibles = `{J : designe(LQ,Kq,J)}`. Une chaîne relie I ∈ Dom à J ∈ Cibles par des
pas `alias` (dans les deux sens). Comme au § 3.2 :
- **R1** : Dom non vide et chaque I a une chaîne ; lien `designation(C, I0, Chaines)` ; hypothèses de connaissance de
  chaque chaîne ; **et `designation_supposee(A, C, [Kq])` sauf si `exhaustif(designe(LT,C))` est certain** (monde ouvert
  par défaut, P7) ;
- **R2** : sinon, s'il y a une chaîne : `designation_chaine(C, Chaine)`, `designation_supposee(A, C, [Kq])` et ses
  hypothèses de connaissance ;
- **par la clé** : si C = Kq et ni Dom(LT,C) ni Dom(LQ,C) n'est certainement exhaustif (vide ou non) :
  `designation_par_cle(C)`, **toujours** avec `designation_supposee(A, C, [Kq])`. Une égalité de clés n'est jamais une
  preuve d'identité (P6).
- **Négation d'un nom.** Soit une assertion niée `nom(A', E', Nom', P')` de porteur présent, de la classe σ(X), de
  clé C' = `cle_de_nom(Nom')`, et une clé Kq lue dans la langue L. La négation de C' **touche Kq** :
  - *certainement* si Dom(LT, C') et Dom(L, Kq) sont certainement exhaustifs et non vides, que leurs faits `designe`
    sont certains et que chaque couple de Dom(LT, C') × Dom(L, Kq) est certainement alias ;
  - *possiblement*, sinon, si C' = Kq ou si un couple de Dom(LT, C') × Dom(L, Kq) est relié par des alias
    quelconques ;
  - *pas du tout* sinon.

  La négation de l'atome `nom(X, [Kq])` (L = LQ) est **certaine** si Kq est certainement touchée, par un nom nié de la
  classe. Elle est **possible** si Kq est possiblement touchée, sans l'être certainement :
  `negation_autre_designation(nom(R, [Kq]))` ; un appui par Kq la porte alors. Si Kq est certainement touchée, un appui
  par Kq ne certifie rien.

  Pour une liste (D24), l'appui négatif de `nom(X, Ks)` demande que chaque clé de Ks soit certainement touchée. Une
  négation qui ne touche aucune clé d'appui ne retire rien : « Paul, qui n'est pas Pierre » est `etablie` par PAUL. Une
  négation qui touche la clé par laquelle passe l'appui le rend conditionnel, même si une autre clé de la liste n'est
  pas touchée.
- **La prémisse d'un appui de nom** (assertion `nom(A, E, Nom, P)`, clé C, classe R) est l'atome `nom(R, [C])` lu dans
  LT. Elle est niée **de façon certaine** par un nom nié de la classe (porteur présent, tout énonciateur) de **même
  forme d'origine** (le même `Nom`), ou dont la clé touche certainement C (règle précédente, L = LT). Elle est niée
  **possiblement**, avec `negation_autre_designation(nom(R, [C]))`, par un nom nié dont la clé touche possiblement
  C : la même clé sous une autre forme, ou un couple relié. Une prémisse que K, par ses seuls faits certains, dit
  niée ne certifie rien (0.3, § 4.3), comme en 0.3 avec l'alias clos.
- **Distinction documentaire certaine** entre deux classes : les noms admissibles (0.3 : de l'auteur, porteur présent,
  non contestés, D50) de chacune ont une désignation certainement exhaustive et non vide, aux faits `designe`
  certains, et chaque couple de candidats est
  certainement `distincts` (aux alias certains près), et D26 vaut sur les candidats (aucun nom porté par l'une n'a un
  candidat relié, par des alias quelconques, à un candidat **des noms admissibles** de l'autre ; 0.3 : « le nom
  documenté de l'autre »). **Seule elle réfute `meme`** (fondement
  `documentaire(Source)`) ou donne (1,1) dans une classe. Une distinction seulement possible ne réfute rien ; un `meme`
  qu'elle touche est vrai sous `negation_autre_designation(meme(X,Y))`. `distincts(X,Y)` : établie, documentaire
  certaine, sinon `distinction_supposee` (aucune clé commune et aucun candidat relié).
- La contrainte est `documentaire(I1, I2, Src, Cles1, Cles2)`, avec I1 et I2 les plus petits candidats des classes de X
  et de Y, Src la plus petite source d'un fait `distincts/3` certain entre leurs classes d'alias certains, et Cles1, Cles2
  les listes triées des clés des noms admissibles de chaque classe (B1, 14/12). Le vérificateur recalcule ces clés et
  rejette une liste tronquée ou augmentée. La sortie en déduit les postulats et les connaissances dont la contrainte
  dépend. Avant cet ajout, une clôture postulée sur un nom de la classe qui ne désigne pas le plus petit candidat
  échappait à `qualification.postulats` (contre-exemple : DAVID et ROI sur une même entité, clôture de ROI postulée).
- Dans `negation_autre_designation(meme(X, Y))`, X et Y sont les termes de la requête, comme dans
  `distinction_supposee(X, Y, N1, N2)`. Le `meme` est justifié par `contrainte(egalite)`.
- **Les candidats retenus** d'une hypothèse `designation_supposee(O, C, Ks)` sont Ret(O, C, Ks) = {I ∈ Dom(LT, C) : I
  est relié, par des alias quelconques, à un individu de Cibles(LQ, Ks)}.
  - Ils ne dépendent que du contenu de l'hypothèse, jamais du lien cité (R1, R2, « par la clé ») ni de l'individu
    témoin.
  - Un Ret vide veut dire que la désignation supposée porte sur un individu que K ne connaît pas : il n'entre dans
    aucune incompatibilité.
- **INC-5** : deux appuis de nom d'une même classe, de la même occurrence ou de deux occurrences, dont les candidats
  sont non vides et n'ont aucun couple relié (alias quelconques ; un couple dont les classes d'alias certains sont
  reliées par un `distincts` certain n'est pas relié, B5). Les candidats d'un appui sont Ret(O, C, [Kq]) s'il
  porte `designation_supposee`, et sinon les individus de Dom(LT, C) reliés à Dom(LQ, Kq) (comme pour INC-6).
- **INC-6** : deux classes A et B que la preuve tient pour distinctes (une contrainte `distincts` de la preuve, quel
  que soit son fondement). Pour chacune, Comp(R) est l'intersection, sur les appuis de nom de ses occurrences dans la
  preuve, des composantes d'alias quelconques de leurs candidats non vides. Les candidats d'un appui sont
  Ret(O, C, [Kq]) s'il porte `designation_supposee`, et sinon les individus de Dom(LT, C) reliés à Dom(LQ, Kq).
  La preuve est incompatible si Comp(A) et Comp(B) sont non vides et forment ensemble une seule composante. INC-6 se
  contrôle sur la combinaison entière d'appuis : elle n'est pas monotone.
- **L'exhaustivité d'une désignation** (P5, Q2). Un fait `exhaustif(designe(L, Cle))` n'est compilé que d'une source
  déclarée : une relation `exhaustivite_designation` (langue, clé, liste des individus déclarés), jugée comme toute
  relation, ou un postulat du K nommé. Jamais de l'importation d'une ressource, ni du seul fait qu'un individu est
  nommé.
  - INV-X1 et INV-X2 valent pour lui, avec pour membres les individus de Dom(L, Cle).
  - Aucune source n'est déclarée à ce jour : toute conclusion par nom d'un K compilé porte `designation_supposee`. Le
    choix d'une source en production revient à la propriétaire.
- **En mode `attestees_seules`**, une clé (L, Cle) dont un fait `designe(L, Cle, I)` est retiré garde ses `designe`
  certains et n'a aucun `exhaustif(designe(L, Cle))` visible. **INV-K4** s'étend : une clé dont un `designe` est retiré
  n'a aucun `exhaustif(designe/2)` visible.
- **INV-K5** est une précondition de K, contrôlée au chargement et par le validateur. `satisfaire/5` et le moteur de
  référence la contrôlent aussi à la première utilisation d'un K, une fois par signature de K (correction 14), et
  lèvent `error(k_invalide(inv_k5(I1, I2)), _)`. Le vérificateur rejette avec la raison `fondements`. Jamais un
  repli.
- **INV-X1 des désignations est aussi une précondition de K (14/12, après la revue).** Un `exhaustif(designe(L, Cle))`
  visible de fondement `attestee` dont un `designe(L, Cle, I)` visible n'est pas de fondement `attestee` rend K invalide
  (INV-X1, § 1.3 et § 6). À l'exécution, `exhaustif(designe(L, Cle))` clôt Dom(L, Cle), l'ensemble des `designe` visibles :
  INV-X2 y est vrai par construction, et une désignation « contraire à une désignation close » ne peut être qu'un membre
  non attesté d'une clôture attestée. Le compilateur (`valider.pl`) ne produit pas un tel K ; un K fourni directement à
  l'interface peut en produire un. `satisfaire/5` et le moteur de référence le contrôlent comme INV-K5, à la première
  utilisation par signature de K, et lèvent `error(k_invalide(inv_x1(L, Cle, I)), _)`. Le vérificateur rejette avec la
  raison `fondements`. L'oracle refuse déjà un tel K (`valider_individus`, `KInvalide`). C'est ce qui rend redondante la
  clause « aucune désignation supposée ne contredit une désignation close », retirée de B4. (Une clôture postulée ou
  proposée peut avoir des membres non attestés : elle dit seulement que la liste est complète.) **Ordre des deux préconditions :**
  INV-K5 se contrôle d'abord, puis INV-X1 ; un K qui viole les deux lève l'erreur d'INV-K5. Dans chacune, le témoin est le
  premier dans l'ordre standard des termes. Le contrôle porte sur les `exhaustif(designe(L, Cle))` clos (L et Cle
  instanciés) : les faits schématiques du K⁺ de `inclusion.pl`, attestés par construction, n'y entrent pas.
- Une chaîne est la liste `[I, …, J]` de ses identifiants. Ses faits sont `designe(LT, C, I)`, ses pas et
  `designe(LQ, Kq, J)`, avec Kq la plus petite clé de Ks dont ce fait est certain, sinon la plus petite clé de Ks qui
  désigne J.
- Un pas (A, B) se nomme `alias(A, B)` si ce fait est certain, sinon `alias(B, A)` s'il est certain, sinon celui des
  deux qui existe, en commençant par `alias(A, B)`.
- La chaîne canonique est la plus petite pour (faits non certains, longueur, ordre standard).
- I0, dans `designation(C, I0, Chaines)`, est le plus petit individu de Dom(LT, C). INC-1 ne le vise pas.
- Un `exhaustif(designe(LT, C))` visible et non certain se traite comme absent : `designation_supposee`, sans
  hypothèse de connaissance sur l'exhaustif.
- « Par la clé » est un candidat de plus, rangé avec R1 et R2 par le § 3.2.

## 7. Le protocole JSON (version 1.1)

`"raisonneur": "noyau-0.4"`, `"protocole": "1.1"` (champs ajoutés et vocabulaire étendu : version mineure). Ajouts :
`versions.k_mode` (`attestees_seules` | `complet` | `historique` avec ses options), `versions.langues` (`{"texte":…,
"requete":…}`). Chaque hypothèse : `{"nature", "contenu"}`, et pour une connaissance `"fait"`, `"provenance"`,
`"conditions"`. Natures (liste fermée) : `lecture_sens`, `inventaire_non_exhaustif`, `connaissance_non_attestee`,
`connaissance_contestee`, `identite`, `designation`. Au niveau du code : `qualification.connaissances_non_attestees` et
`connaissances_contestees` deviennent des listes (les faits des hypothèses de ses preuves ; `null` reste réservé à
`noyau-0.3`) ; `qualification.postulats` (nouveau) liste les postulats employés par ses preuves (une conclusion par
convention reste identifiable). Exploitabilité inchangée : un `conditionnel` n'est jamais exploitable automatiquement.

Arbitrages de la propriétaire du 19/12 (Q-A2, Q-A3, Q-A4) ; aucun statut, aucune preuve, aucun terme `refutation/3` ne change :
- **Postulats des réfutations (Q-A3 (a)).** Pour un code `suffisante_ecartee`, chaque réfutation à fondement documentaire porte, après ses
  fondements du noyau, une chaîne `postulat(P)` par postulat des faits dont dépend chacune de ses contraintes `meme` réfutées
  documentairement : l'ensemble de faits est celui de B1 (`faits_de_contrainte/4`, § 6) appliqué à la justification
  `documentaire(I1, I2, Src, Cles1, Cles2)` que le noyau relève (`satisfaction:justifications_des_refutations/1`, par requête et par
  substitution, hors du terme `refutation/3` et du budget ; pour une réfutation de `meme` sur une même classe, les clés des deux noms
  admissibles et le couple de candidats certainement distincts). Les chaînes sont triées, sans doublon, dans `ecartes[].fondements` et dans
  le détail de la raison `refutation_locale` (listes égales). Une réfutation sans postulat est écrite à l'identique. **Limite :** seuls les
  postulats des distinctions documentaires ; les autres fondements (`auteur`, `cite(S)`, `texte`, négation d'un atome) n'en ont aucun. Le
  protocole 1.3 est inchangé (liste de chaînes). Une réfutation documentaire sans justification relevée est une erreur, pas une liste vide.
- **Clôture postulée (Q-A4 (a)).** Un code `etabli` dont une preuve emploie un fait `exhaustif(_)` (clôture de désignation ou clôture lexicale)
  fondé par un postulat est `exploitable: false`, raison « clôture postulée » : il reste accessible, entier, mais n'est pas utilisable pour
  produire des données d'entraînement fiables. Les postulats d'inclusion, de `distincts` et d'`alias` ne changent rien. Cette raison vient
  après « K d'essai » et « hypothèse non attestée », avant « K en mode attestees_seules… » (point 10, R2-3).

Champ facultatif : `versions.reglages.index_perime` (chaîne non vide), présent seulement quand la commande a servi, par la dérogation
`OEDIPAMAAS_INDEX_PERIME=accepter`, une chaîne de la base (libelles_lus, definitions_index, requetes_index) que le code chargé n'a pas produite (la chaîne dit quels maillons et pourquoi) ; absent
sinon. Un client qui ne le connaît pas l'ignore (champ ajouté : version mineure). Voir `docs/INSTALLATION.md`.

Champ facultatif, des versions 1.1 et suivantes du protocole (1.1, 1.2 et 1.3) : `versions.preference` (`{politique, version, index}`), la politique de préférence entre preuves admissibles qui a
rangé les candidats de même coût (option `--preference`, défaut `historique`) ; `index` est `null` sous `historique`, sinon l'identité
de l'index des rangs de sens (fichier, sha256, définition, empreinte du code, convention de nœuds, ressources, paramètres, et
`perime` sous la dérogation). Il n'entre pas dans la preuve (`preuve/6` garde ses quatre versions). Voir
`docs/POLITIQUE_PREFERENCE.md`, § 5 et § 13.

Version 1.2 : la sortie ajoute par code un classement de présentation, `usage` (certifié, à appui lexical direct, exploratoire, hors
usage), et par preuve `appui_lexical`, sans changer aucun champ ci-dessus ; voir `docs/USAGES_SORTIE.md` et `docs/INTEGRATION_NOYAU.md`, § 3.

Version 1.3 (F-27, décision du 15/12) : la condition nécessaire compilée ne fonde aucun statut (INV-NEC), son calcul est diagnostique ; `complet`
(code, document) devient la complétude **décisionnelle** (la condition suffisante et la vérification de ses preuves), et la sortie ajoute
`complet_diagnostic`, `satisfaction.necessaire_etat` (`absente` | `calculee` | `interrompue` | `mal_formee`), `interruption_diagnostique` et, au
manifeste, `incomplets_diagnostiques`. L'annexe `annexe(Complet, Necessaire)` de `codage.pl` garde sa forme ; `Necessaire` est un statut d'un
calcul complet, `aucune`, `mal_formee` ou `interrompue(S)` ; les statuts et la vérification des suffisantes sont calculés avant le lot des
nécessaires. Voir `docs/INTEGRATION_NOYAU.md`, § 3, « Protocole 1.3 : complétude décisionnelle et diagnostique (F-27) ».

Version 1.6 (étape 0 de la V1, 24/12) : sans champ ajouté, `appui_lexical_direct` exige une requête `compilee` ; voir `docs/USAGES_SORTIE.md`, § 4.

## 8. Les tranches

**Tranche 1** (langue, `fondement/2`, exhaustivité ; `sens`, `sous`, `inclus`).
- Fichiers : `socle/satisfaction.pl`, `socle/satisfaction_reference.pl`, `socle/verificateur.pl` (§ 3 à 5) ;
  `socle/codage.pl` (LT de `doc/2`, LQ de `requete_compilee/8` ; index par langue sur tous les faits visibles) ;
  `socle/inclusion.pl` (K⁺ : ses mots `$noeud:T` exhaustifs et attestés) ; `k/compiler.pl`, `k/connaissances_k.pl`,
  `k/commun_k.pl` (`modes_connus([attestees_seules, complet])`), `k/format_k.pl`, `k/valider.pl` (INV-X1, X2, K1 à K4) ;
  `k/adaptateur_historique.pl` (nouveau) ; `socle/protocole.pl`, `socle/sortie_noyau.pl` ; `tests/oracle/oracle_noyau.py`,
  `tests/oracle/differentiel.py` ; les K de test (adaptés : `sens/4` = les sens conceptuels de 0.3, tout attesté et
  exhaustif) ; `tests/plunit/test_noyau_04.pl` (les cas), générateurs étendus (deux langues, homographes, fondements et
  exhaustivités tirés).
- Invariants testés : (i) avec un K tout certain, exhaustif et sans langue, la vue 0.4 égale la vue 0.3 hors INC-3 ;
  (ii) G1 : une preuve sans `connaissance`/`negation_non_etablie` n'emploie que des faits certains ; (iii) G3 : toute
  substitution fausse sous K l'est encore sous K privé de ses faits non certains ; (iv) `attestees_seules` ⇒ aucune
  hypothèse de connaissance ; (v) vues identiques des deux moteurs et de l'oracle ; (vi) banc de mutations (§ 5).
- Inchangé : le graphe et `assertions.pl`, la syntaxe des requêtes, § 1.1, Belnap, le tableau des statuts, le budget,
  D31, les noms (règles 0.3, clés attestées seulement).

**Tranche 2** (individus et noms propres). Fichiers : les mêmes moteurs et le vérificateur (§ 6), `k/compiler.pl`
(`designe`, alias et distinctions sur identifiants), `k/connaissances_k.pl`, l'adaptateur (aucun individu ; option
`individus(convention_cle)` : un individu `cle(C)` par clé, désignation exhaustive par postulat, pour la comparaison
seulement), `codage.pl` (index des noms par candidats), `inclusion.pl` (voir ci-dessous),
l'oracle. Invariant : sans individus ni convention, aucune conclusion par nom n'est sans hypothèse.

`inclusion.pl` : `$cle:C` désigne exhaustivement `$ind:C`. K⁺ remplace les individus, alias et distinctions de K par
ces individus fictifs.
- Ses `incluse` restent sûrs : la négation d'une liste de clés se lit clé par clé, et la prémisse d'un nom suit la
  négation d'atome (§ 6).
- Ses `non(Cas)` qui dépendent d'un nom sont des contre-exemples **dans K⁺**, pas forcément dans K : un alias certain
  de K n'y est pas vu (limite déclarée). Les mesures les comptent à part.

Les comparaisons avec 0.3 (différentiel 0.3, `outils/`, `tests/test_oracle.py`) emploient l'adaptateur avec ses trois
options `exhaustivite(convention_d30)`, `wolf(convention_d30)` et `individus(convention_cle)`. L'invariant du § 1.4 s'y
étend : la vue de 0.3, hors INC-3.

## 9. Les mesures attendues (agent de qualification ; bancs de développement seulement)

- **Par langue LT** (fr, en) et par mode de K : nombre de codes `etablie` (inconditionnels) et
  `etablie_sous_hypotheses` (conditionnels) de la condition suffisante ; pour les conditionnels, la **signature** de la
  première preuve (ensemble de ses natures), comptée par signature ; les faits non certains les plus fréquents, par
  ressource de provenance ; le nombre d'occurrences de mots ayant au moins un `sens/4` (ce que le mode `complet` rend
  utilisable en français).
- **Attribution d'une omission** (un code de la référence non `etablie`), première règle qui s'applique :
  1. compilation non `compilee` → **compilation des définitions** ;
  2. `etablie_sous_hypotheses` → par nature : `connaissance(sens…)` → **lexicalisation** ; `connaissance` d'un pas, d'un
     alias, d'un `exhaustif`, ou `inventaire_non_exhaustif` → **connaissances** ; `lecture_sens`, `designation` →
     **désambiguïsation** ; `identite` → **représentation** ; plusieurs natures : chaque cause est comptée, et le cas
     est compté « mixte » ;
  3. `incomplet` → **inférence** (budget, délai) ; `contradictoire`, `ecartee` → **négation**, revue à la main ;
     `non_certifiee` dont les sélections tombent sur INC-1 à INC-4 → **désambiguïsation** ;
  4. `inconnue` : pour chaque atome manquant de `partiel` : aucune assertion de la bonne sorte sur un référent présent →
     **lecteur** ; une assertion dont le mot n'a aucun `sens/4` dans LT → **lexicalisation** ; un mot dont aucun sens
     n'atteint le type → **connaissances** ; aucun atome manquant (les appuis existent, la structure manque) →
     **représentation**.
  Contre-épreuve facultative : rejouer avec l'enveloppe de diagnostic `k_tout_certain` (tout fait certain, tout
  inventaire exhaustif ; jamais en production) ; un code qui y devient `etablie` a pour cause le statut des
  connaissances. Les mesures défavorables sont gardées ; aucune référence scellée n'est lue.
