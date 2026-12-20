# Contre-revue des corrections du garde-fou C_E (état commité b27a35e6)

Rôle : auditeur sémantique. Date : 20/12. Arbre : `/home/user/wt-qa1`, branche `claude/project-thread-cb651g-qa1`, propre (rien de non commité).
Aucun fichier du dépôt n'a été modifié. Aucune référence scellée ni aucun jeu de qualification n'a été ouvert.

Lu : `RAPPORT.md` des corrections (`corr_ce`) et des tests (`tests_ce2`), ma revue `REVUE_SEMANTIQUE.md`, `SPEC_CE.md`, le diff b27a35e6 pour
`alias_refutes.pl`, `oedipamaas.pl`, `sortie_noyau.pl`, les docs et l'outil. Pour le point 3, lu aussi la lecture d'INC-5/INC-6 dans
`verificateur.pl` (`lien_de_nom`, `retenus_de`, `inc5`, `inc6`) et `alias_liste/5` dans `satisfaction.pl`.

Tests relancés (sorties dans `contre/`) : `test_ce_corrections` 19/19, `test_alias_refutes_unitaire` 46/46, `test_garde_alias_refutes` 102/102,
`outils/diagnostic_b5/tests/test_diagnostic_b5.pl` 35/35.

Contre-exemples exécutés : `contre/ce2.pl` → `contre/sortie_ce2.txt`. Relancer avec
`cd /home/user/wt-qa1/tests/plunit && LC_ALL=C.UTF-8 swipl /home/user/brouillon/revue_ce/contre/ce2.pl`.

| cas | contenu | résultat |
|---|---|---|
| CE-1 | `inc6_direct`, plus un `alias(e_1, e_2)` étranger, **sans fondement** (INV-K1 violé), hors de la composante de la requête | noyau seul : `etablie` ; document sous l'enveloppe : **exception** `error(fondement_absent(alias(e_1,e_2)),_)` |
| CE-2 | `inc6_direct`, l'interface de K étant **importée** d'un autre module (`import/1`) | `alias_refutes` = `[]`, aucun verdict K⁻ : `exploitable: true`, alors que le même K défini localement est marqué |
| CE-3 | un code sans rapport avec les alias réfutés (12 alias réfutés étrangers) ; verdicts K⁻ absents | `incomplet(0,1)`, **repli « (liste non restreinte) »** avec les 12 relations ; sur le chemin complet sans panne : `accepte` sous K⁻, `exploitable: true` |
| CE-4 | trois K successifs de même nom (alias réfuté changé, puis plus aucun) | K⁻ suit K ; prédicats d'interface définis identiques ; aucun K⁻ pour le troisième |

## 1. `alias_refutes.pl` : K⁻ construit à l'exécution

**Conforme**, avec un point à corriger.
- K⁻ lit K à l'exécution par `'$origine'/1`. Aucune clause compilée ne référence le module, et le test sur un module temporaire passe (garde complète
  jusqu'à `codes_vers_json`).
- `oublier_k_moins/1` vide K⁻ et oublie les deux mémos.
- Pas de cache périmé :
  - les mémos sont clés par K et par sa signature (générations de tous les prédicats locaux) ;
  - un K⁻ refait a des clauses neuves, donc une signature neuve ;
  - le vérificateur n'a pas de table ;
  - CE-4 confirme qu'avec deux K de même nom, K⁻ suit le K courant (alias, désignations, version).
- Remarque : quand le K courant n'a plus d'alias réfuté, l'ancien K⁻ n'est pas vidé. Il répond encore, en déléguant au K courant. Aucun
  consommateur ne le lit, puisque `k_sans_alias_refutes/2` échoue.
- **À corriger (non bloquant ; CE-2).** `k_a_des_alias/1` exclut un `alias/2` importé, et `construire_k_moins/3` exclut tout prédicat importé. Or le noyau
  et le vérificateur lisent K par `predicate_property(K:H, defined)`, qui inclut les prédicats importés.
  - Conséquence : sur un K à interface importée, la garde est désactivée sans aucun message. Un code dépendant (C_E) reste `certifie`. C'est un repli
    silencieux, et le K ne respecte pas la définition de SPEC_CE § 2 (« visible dans K (K:alias/2) »).
  - Les K de production (`connaissances_k`, `adaptateur_historique`) définissent leur interface localement. Ils n'ont d'ailleurs aucun alias non
    attesté : rien n'est touché aujourd'hui.
  - Options :
    - (a) traiter l'import comme la définition locale, pour l'interface. Seul l'héritage de `user` (K simulé de la traduction) reste exclu ;
    - (b) lever une erreur nommée quand K a des alias visibles mais importés.

## 2. `oedipamaas.pl`, `noter_verdict_moins/5`

**Conforme** pour tout ce qui est demandé.
- Seul `error(_, _)` est rattrapé, autour de la construction de K⁻ et du vérificateur sous K⁻. Un échec de l'un ou de l'autre devient une `error/2`
  nommée.
- Le verdict est alors `non_verifie` et un avertissement est émis. La qualification est le cas 5 (« incomplète »), jamais « aucune des N ».
- `soft(_)`, `time_limit_exceeded` et un terme quelconque traversent.
- Le drapeau est remis par `setup_call_cleanup` et par `remettre_couts`.
- Le verdict sous K n'est pas écrasé : l'appel sous K⁻ ne passe pas par `noter_verdict/3`, et le fait est distinct.
- Les tests couvrent chacun de ces points.

**Question posée : une erreur dans `alias_refutes/2` lui-même traverse. À décider par l'orchestrateur ; ma recommandation est (a).**
- **Fait (CE-1).** Un alias étranger sans fondement suffit. Le noyau ne le lit pas : `etablie`. Mais `alias_refutes/2` parcourt tous les `K:alias/2`
  et lève `fondement_absent` dès qu'une preuve est acceptée. Le document passe en erreur interne.
  - Cela arrive même sur un K qui n'a **aucun** alias réfuté. A4 (« sans alias réfuté : sortie identique octet pour octet ») ne vaut donc que pour un K
    qui respecte INV-K1.
  - Autres erreurs possibles à cet endroit : `fondement_multiple`, et les erreurs de ressource. `k_invalide` (INV-K5) serait déjà levée par le noyau
    sur le même K.
- **Sûreté.** Le résultat est acceptable : aucun code n'est rendu exploitable, l'erreur est visible et non silencieuse. C'est aussi cohérent avec la
  règle « K invalide : une erreur, jamais un repli ».
- **Mettre la prudence là aussi ne suffit pas.** `sortie_noyau` rappelle `alias_refutes/2` dans `qualification_alias_refutes/4` et lèverait la même
  erreur. Une prudence complète demande un troisième état (« alias réfutés non calculables ») jusque dans la sortie, donc une extension de SPEC_CE § 3.
- Options :
  - (a) garder la traversée, comme pour une K invalide. Corriger les textes qui promettent « jamais un document en erreur » (point 4) et ajouter un test
    qui fixe ce comportement ;
  - (b) prudence complète, en commande et en sortie, avec un état « non calculable » rendu comme le cas 5 : modification de la spécification.

## 3. `alias_refutes_pertinents/4` (R)

**Conforme : pas de faux négatif de visibilité.** L'argument ci-dessous a été vérifié sur le code du vérificateur.
- Un lien de nom accepté porte la clé du nom : `lien_de_nom/4` exige `Cl0 == Cl`. Les clés de la requête (`nom(X, Ks)`) sont aussi dans la preuve.
- INC-5 et INC-6 ne lisent que des alias de K du point de vue de Ret ⊆ Dom(LT, Cl) = {I : `designe(LT, Cl, I)`}, par `famille(C, tout, I, _)`
  (`rejoint`, `composantes_de`), ou des alias certains (`couple_certain`), qui ne sont jamais réfutés.
- Un alias réfuté dont le retrait change INC-5 ou INC-6 est donc dans la composante d'alias quelconques (K complet) d'un individu `K:designe(_, Cl, I)`.
  `candidats_des_preuves/3` contient cet individu, et `alias_liste(K, tout, ...)` admet tous les pas.
- Dans le cas 1 (C_E), R contient donc toujours la relation en cause. Les tests r6, X6, « par alias certain » et « par alias réfuté seul » passent.
  **Aucune troncature** : 12 relations rendues en entier (CE-3).

**Le repli « (liste non restreinte) » est correct, mais le texte qui le présente est faux (à corriger, voir 4).**
- Le repli ne se produit jamais dans le cas 1. Il se produit en revanche dans les cas 2 et 3, quand le code ne touche à aucun alias réfuté et que ses
  verdicts K⁻ manquent : échéance passée entre K et K⁻, erreur sous K⁻, appelant en `reglage/3` ou `/4` (CE-3).
- R est alors la liste de **tous** les alias réfutés de K, sans borne. Sur un K réel à nombreux alias réfutés, la raison peut devenir très longue.
- C'est conforme à SPEC_CE (« à défaut de pouvoir le restreindre ») et prudent : le code est inexploitable. Mais « cela ne devrait pas arriver » est
  inexact.
- Remarque : un R vide est la preuve, par l'argument ci-dessus, qu'aucune preuve rendue ne peut relever de C_E. Rendre alors « aucun effet » serait
  plus juste, mais c'est une modification de SPEC_CE § 3 : à décider par l'orchestrateur, pas pour ce lot.

**Remarque.** SPEC_CE § 3 dit encore « bornée à 10 éléments, suivie de (+n autres) ». L'abandon de la troncature est une décision de l'orchestrateur,
appliquée au code et aux tests. Le texte de la spécification est à mettre à jour (orchestrateur) pour que code et spécification ne se contredisent pas.

## 4. Les textes

- `NOYAU_0_4.md` § 6 : **conforme**.
  - La garde y couvre le déblocage « par une arête réfutée », pour les conclusions établies sans hypothèse.
  - X1 (avec la vérité vide et INC-5 **et** INC-6) et X2 sont déclarés non couverts. Le lot 2 et l'absence de preuve indépendante aussi.
  - L'extension relève d'une décision de la propriétaire.
  - Remarque : « seule la colonne `inc6_composante_contaminee` le signale » vaut pour les cas exécutés (voir 5) ; ce n'est pas un résultat général
    démontré.
- `USAGES_SORTIE.md` : **conforme**, sauf un point **à corriger**.
  - Conforme : l'unité est le code ; seule la forme 1 établit une dépendance ; aucune preuve d'absence ; X1 et X2 ne sont plus réduits à K = K⁻ ; le lot 2
    est un diagnostic ; G-3 est rappelé.
  - À corriger : « Si cet ensemble était vide alors que la garde s'applique (cela ne devrait pas arriver) » est faux (CE-3). Proposition : « cela
    n'arrive pas pour la forme 1 ; pour les formes 2 et 3 d'un code étranger aux alias réfutés, R est la liste de tous les alias réfutés de K ».
- `INTEGRATION_NOYAU.md` : **à corriger**, deux affirmations.
  - « jamais un document en erreur » : elle est limitée aux erreurs « en construisant K⁻ ou sous K⁻ », mais CE-1 met un document en erreur par le calcul
    des alias réfutés.
  - « Sur un K sans alias réfuté : aucun effet, sortie identique octet pour octet » : elle suppose un K valide (INV-K1).
  - Selon la décision du point 2, ajouter : « une K qui viole INV-K1 sur un alias met le document en erreur ».
- En-tête de `alias_refutes.pl`, l. 36 : même phrase « cela ne devrait pas arriver » : **à corriger**.
- En-tête de `test_ce_corrections.pl` (« jamais un document en erreur ») et message du commit b27a35e6 (« jamais d'erreur du document ») : même
  sur-affirmation. Pour le commit, ne pas réécrire l'historique ; corriger dans le prochain commit et le dire.
- En-tête et commentaires de `sortie_noyau.pl` : **conformes** (ordre des raisons, formes /3, /4, /5, /11, /12).
- `outils/diagnostic_b5/LISEZMOI.md` : **conforme**. « C_X et C_C la voient » est corrigé (INC-5 seulement). Le lot 2 est diagnostic. La colonne est
  déclarée sur-approximante et sans production. Remarque : « Voit les formes X1 et X2 » est un constat sur les cas exécutés (voir 5).

## 5. Colonne `inc6_composante_contaminee`

**Conforme.**
- Elle est déclarée « sur-approximation, diagnostic seulement, aucune production, aucune qualification », dans le LISEZMOI, dans l'en-tête de
  `critere_b5.pl` et dans le résumé.
- Aucun fichier de `oedipamaas/` ne charge `critere_b5`, `diagnostic_b5` ou cette colonne (`grep`).
- Lot 2 : `hors_lot1`. Une erreur de calcul s'affiche dans la colonne (`erreur(...)`, `echec_du_calcul`), jamais en `faux`.
- L'écart d'interprétation du rapport (tous les appuis de nom, pas seulement les classes d'une contrainte `distincts`) élargit la sur-approximation. Il
  est déclaré. J'y souscris : sans lui, X2 ne serait pas vu.

Remarques :
- La colonne prend les composantes des candidats selon la lecture du **prototype** : une seule clé Kq par lien de désignation (`cle_et_kq`). Le
  vérificateur prend, lui, toutes les clés de Ks. Elle sur-approxime donc par rapport au prototype ; par rapport au vérificateur, ce n'est pas démontré
  dans le cas d'une requête à plusieurs clés. D'où mes réserves de forme sur « voit X1 et X2 » et « seule … le signale » (point 4).
- `composante_contaminee_de/3` rattrape tout terme, pas seulement `error/2`. C'est sans conséquence ici : la limite du lot est contrôlée entre deux
  conclusions, et le terme reste visible dans la colonne.

## Synthèse

- **Bloquant : aucun.**
- **À corriger :**
  - CE-2 : alias ou interface importés, garde désactivée sans message ; options (a) ou (b) ;
  - les textes « cela ne devrait pas arriver » (USAGES, en-tête d'`alias_refutes.pl`) ;
  - « jamais un document en erreur » et « identique octet pour octet » sans la condition INV-K1 (INTEGRATION, en-tête du test, message du commit).
- **À décider (orchestrateur) :**
  - point 2 : traversée de l'erreur d'`alias_refutes/2`, recommandation (a), garder la traversée et le dire ;
  - mettre SPEC_CE § 3 en accord avec l'abandon de la troncature ;
  - en option, « R vide ⇒ aucun effet ».
- **Remarques :** l'ancien K⁻ n'est pas vidé quand K perd ses alias réfutés (sans consommateur) ; la sur-approximation de la colonne n'est pas démontrée
  par rapport à la lecture du vérificateur à plusieurs clés.
