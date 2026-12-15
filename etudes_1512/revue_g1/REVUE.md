# Revue ciblée : garantie structurelle G1 (F-26 (b), 15/12)

Rôle : auditeur sémantique (revue ciblée d'une modification critique du noyau). Lecture seule du dépôt.

Objet : branche `claude/project-thread-fg1g4c` (worktree `/tmp/wt-g1`), `git diff origin/main...HEAD`, 4 commits
(135ab5a, 03309f9, b944e76, 3207b88). Fichiers touchés : `oedipamaas/socle/satisfaction.pl` (+8/-1),
`oedipamaas/socle/preference.pl` (en-tête seulement), `docs/POLITIQUE_PREFERENCE.md`,
`tests/plunit/test_preference_classe.pl`, `tests/plunit/test_preference_g1.pl`, `tests/plunit/test_preference_g1_spec.pl`.

Brouillon (éphémère) : `/tmp/brouillon_auditeur_g1/`.

## Verdict

**Accepter avec corrections.** Le code est conforme à la spécification et à l'exigence de la propriétaire ; aucun
contre-exemple n'a été trouvé. Les corrections demandées sont documentaires (C1 à C4) ; C5 porte sur la lisibilité d'un
fichier de tests et ne bloque pas.

## 1. Adéquation : `nom/2` est-il le seul atome dont l'ordre porte la classe ?

**Conforme.**

- Grammaire (`requetes:atome/1`) : `type/2`, `nom/2`, `propriete/2`, `evenement/2`, `role/3`, `relation/3`, `genre/1`.
  `atome_par_cle/2` ne produit des `nom(R, [Kq])` que pour un atome `nom(R, Ks)`, et rend tout autre atome tel quel :
  le test `Ai = nom(_, _)` sur l'atome lié couvre exactement les candidats d'atome `nom`, ni plus ni moins.
- Le théorème 1 de la note formelle (`/tmp/wt-donnees/etudes_formelles/formel_classe_pref/NOTE.md`, § 2.5) a pour
  hypothèse que les deux ordres « gardent L en clé primaire et coïncident sur les listes Cᵢ, i ∈ N ». Sous G1, la
  seconde condition est vraie pour toute politique, par construction. La première est posée par le noyau (la
  politique ne rend que la deuxième composante de `c(L, Cle, H, Ap-Ai2)`).
- J'ai confronté au code les points de la preuve qui pourraient faire porter la classe par un atome hors `nom` :
  - INC-1 ne lit que des liens lexicaux (`lien_s0/3` : `couverture/3` et `chemin/2`) ;
  - INC-5 étendue (`inc5_appuis_violee/3`) et INC-6 (`comp_de_classe/6`) ne lisent que des `r(nom(R, [Kq]), …)` ;
  - INC-3 et INC-5 (hypothèses) ne lisent que les hypothèses ; un candidat nul n'en apporte aucune ;
  - INC-4, `premisse_niee/4` : ses quatre prémisses (l'atome en LQ, la base en LT, le type du porteur, l'événement du
    rôle) sont exactement celles dont `hypothese_d_appui/5` (par `hyps_neg/5`) fait des hypothèses. Une prémisse
    niée possiblement donne une hypothèse ; niée certainement, elle écarte le candidat. Un candidat nul hors `nom` ne
    peut donc pas être visé (lemme 3), ce qui confirme dans le code l'étape clé du découplage (lemme 4).
  - Rôles : un seul candidat par σ (lien `egal`).
- `certifiable/5` et `preuve/6` passent tous deux par `retenus_conjoints/8`, puis par `candidats_d_atome/5`, avec la
  même `M:preference/1` (l. 1151 et 1540) : le même choix (V5).
- **Recherche de contre-exemple, exécutée.** J'ai lancé le groupe `g1_toute_politique` de
  `test_preference_g1_spec.pl` (5 politiques à clé de nom, 3 hachages de tout candidat, une clé lexicale, une clé de
  rôle) sous quatre graines autres que celle par défaut (11, 22, 33, 44). Chaque graine porte 72 cas du harnais,
  80 cas tirés, 80 mondes jouets, 400 cas du générateur sensible et les 4 contre-exemples. Les quatre exécutions
  passent : aucun écart de statut, de projection {(σ, classe)}, de `Cmin`, de `NCmin` ou de `Fmin`, et aucune preuve
  rejetée par le vérificateur.
- **Limite.** La suffisance de G1 repose sur le théorème 1, qui est hors de la branche. Je n'ai pas refait toute sa
  preuve ; j'en ai vérifié dans le code les points qui pouvaient lier un atome hors `nom` à la classe (liste
  ci-dessus). Les générateurs ne produisent pas de coréférences entre des entités de mots différents. Ce cas passe par
  le canal INC-4, qui est fermé par l'argument du lemme 3, vérifié dans le code. Je le cite comme un doute résiduel
  faible.

## 2. Invariants

**Conformes.**

- **`historique` est inchangé bit à bit.** La branche `Pol == historique -> msort(Cs0, Cs)` vient en premier et n'a pas
  changé. Le groupe `g1_historique` (5 tests) passe.
- **L reste la clé primaire, et le rangement est une permutation.** La branche G1 fait `msort/2`, qui garde les
  doublons. La branche des clés n'a pas changé.
- **`rang_traduction_cumule` est inchangée en sortie.** Sa clé vaut `r(0, 0)` sur un lien de nom, et l'ordre standard
  de `c(L, r(0,0), Hs, ApAi)` est celui de `(L-Hs)-ApAi`. Le résultat est donc identique bit à bit avant et après G1.
  C'est un argument, pas un test exécuté avec l'index réel.
- **Les erreurs de politique hors `nom` sont préservées.** `politique_cle_absente`, `politique_cle_non_close`,
  `politique_cle_non_deterministe`, `politique_exception` (pour `budget_epuise` et `temps_depasse`) et les exceptions
  propagées telles quelles restent levées. Le groupe `g1_erreurs_hors_nom` (8 tests, dont la frontière nom/non-nom dans
  une même requête) passe.
- **Pas de repli silencieux.** `politique_non_posee` est toujours levée avant la branche G1. Ne pas appeler la politique
  sur un nom est le contrat (§ 4.1, point 6), et non un repli : le résultat est l'ordre historique, défini.
  *Observation :* une requête qui n'a que des atomes `nom`, lancée par `satisfaire/5` directement avec
  `rang_traduction_cumule` sans index préparé, ne lève plus l'erreur d'index (la politique n'est jamais appelée). La
  commande prépare l'index au démarrage, et le résultat est celui du contrat. Je ne demande pas de correction.
- **La référence, l'oracle, le vérificateur et `raisonnement.pl` ne sont pas touchés.** La liste des fichiers du diff
  le confirme.
- **Le critère A n'est pas implémenté.** Le parcours (`choix_conjoint/7`, `retenus_conjoints/8`) n'a pas changé.
- *Observation opérationnelle :* l'empreinte de code de `requetes_index` (`empreinte_code.pl`) couvre les fichiers
  chargés par `compiler_tout.pl`, dont `satisfaction.pl` et `preference.pl`. Après la fusion, la chaîne de la base
  sera dite périmée et devra être recompilée, comme après tout changement du socle.

## 3. Le contrat (documentation)

Le § 4.1 (point 6), le § 4.2 (le pseudo-code du 14/12 conservé, avec la branche ajoutée), le § 4.4, le § 6.1
(G1 imposée, l'ancien texte G3 conservé et marqué), la proposition 2 bis (annotée) et le § 12.3 sont **exacts**. Le
code et l'en-tête de `preference.pl` disent la même chose.

Écarts à corriger :

- **C1 (§ 8.2 et § 8.5 ; à corriger).** Ces deux sections décrivent encore le contrat d'avant G1.
  - Le tableau des contre-exemples du § 8.5 dit encore : « un changement de classe sous une politique adverse qui
    range les noms | possible (proposition 2 bis) | ce n'est pas une preuve fausse : mesure ». Sous G1, aucune politique
    ne range les noms. Un changement de classe ou de statut en calcul complet, sous **n'importe quelle** politique,
    signalerait une rupture de G1 ou du théorème 1, et doit mener à l'**escalade**. La ligne doit être marquée
    « remplacée le 15/12 par G1 », avec la nouvelle règle.
  - Au § 8.2, T3 dit encore que l'identité sur cas72, gen et toy « est une assertion de régression … et non une
    conséquence de la proposition 2 ». C'en est désormais une conséquence (proposition 2 avec G1).
  - Au § 8.2 toujours, T3b ne dit pas que la limite est maintenant documentée contre un noyau sans G1 reconstitué en
    mémoire.
- **C2 (§ 12.2).** Le § 12.3 affirme que le texte « G3, par les tests » du § 12.2 est « conservé, marqué « remplacé le
  15/12 par G1 » ». Le § 12.2 ne porte pourtant aucune marque. Il faut l'ajouter à la puce « Décision de
  l'orchestrateur : option « restreindre », garantie G3 », ainsi qu'à la puce (i) G1 (« portée au bilan » : décidée
  depuis, § 12.3).
- **C3 (§ 6.4, point 1 ; mineur).** La phrase d'origine a été réécrite en place ; il n'en reste qu'une citation
  partielle. Pour suivre la règle appliquée au § 6.1, il faut conserver la phrase du 14/12 en entier, marquée
  « ancien texte, remplacé le 15/12 par G1 ».
- **C4 (§ 12.3, contrôle positif ; mineur).** « Sans la reconstitution, les tests `_sans_g1` échouent (5 échecs sur
  5) » est inexact. J'ai neutralisé la reconstitution (`cl_sans_g1(But) :- once(But)`) dans une copie jetable : il y a
  bien 5 échecs. Ce sont 4 des 5 tests `_sans_g1` (les 4 tests de sensibilité) et le test
  `la_reconstitution_sans_g1_agit_puis_est_restauree`. Le cinquième test `_sans_g1`,
  `le_temoin_de_nom_sans_g1_rend_des_preuves_acceptees`, passe, ce qui est normal : c'est un test de sûreté, pas de
  sensibilité. Il faut l'écrire ainsi.

## 4. Les tests

**Légitimes. Le contrôle positif est établi. La fragilité est acceptable.**

- **Légitimité de l'adaptation de `test_preference_classe.pl`.** J'ai comparé les noms des tests sur main et sur la
  branche : 26 et 32. Aucun test n'est supprimé ni désactivé.
  - Les 4 tests de sensibilité sont renommés `_sans_g1`. Leurs assertions sont **identiques** à celles de main :
    `N >= 1`, `M >= 1`, `Pbs \== []`, `St == etablie`, `Hs == []`, `Os == [e1, n2, n2]`, `Cl == vraie`. Ils sont
    exécutés sous le noyau reconstitué. Rien n'est affaibli.
  - Les jumeaux `_sous_g1` affirment les valeurs **documentées** de `historique` sur `ce_incompletude` (§ 6.1 bis :
    `etablie_sous_hypotheses`, `designation_supposee(n4, 'DDD', ['DDD'])`, `[e1, n1, n4]`). Ces valeurs étaient déjà
    affirmées sur main pour `historique` et `rang_traduction_cumule`. Un jumeau plus fort qu'avant :
    `temoin_change_la_classe_ou_le_statut == 0` et `historique_incomplet_observe == 0` sur le générateur. Le
    changement d'attendu suit le changement de spécification décidé par la propriétaire, pas une sortie du moteur.
- **Fidélité de la reconstitution.** J'ai imprimé avec `portray_clause` la clause reconstituée par
  `cl_sans_branche_g1/2` et celle de `candidats_d_atome/5` sur `origin/main` : elles sont **identiques** (53 lignes,
  `diff` vide). La restauration redonne une clause statique, et un test le vérifie. Si la forme de la clause change, une
  exception est levée.
- **Contrôle positif des nouveaux tests** (exécutés contre une copie de la branche où `satisfaction.pl` est celui de
  main) :
  - `test_preference_g1.pl` : 5 échecs sur 7. Les 2 tests qui passent sont le contrôle négatif hors nom et
    `historique_de_reference`, ce qui est attendu.
  - `test_preference_g1_spec.pl` : 21 échecs sur 48.
- **Résultats sous la branche.** Tous les tests de ces fichiers passent :

  | fichier | tests passés |
  |---|---|
  | `test_preference_g1.pl` | 7/7 |
  | `test_preference_g1_spec.pl` | 48/48 |
  | `test_preference_classe.pl` | 32/32 |
  | `test_preference.pl` | 56/56 |
  | `test_preference_spec.pl` | 140/140 |
  | `test_preference_regressions.pl` | 21/21 |

- **C5 (non bloquant) : `test_preference_g1_spec.pl` est vide sur cas72, gen et toy pour G1.** Contre le noyau de main,
  les tests sur ces sources **passent** aussi. C'est le cas de `cles_de_nom_72_cas`, `cles_de_nom_cas_tires`,
  `cles_de_nom_mondes_jouets`, `defauts_sur_les_noms_*` sur ces trois sources, et `zero_appel_sur_un_atome_nom_72_cas`
  et `_cas_tires`. Aucun candidat de nom n'y atteint la politique. Seuls le générateur sensible et les contre-exemples
  discriminent. Le dire dans l'en-tête, ou ajouter une assertion de couverture par source. Sans cela, ces tests se
  lisent comme des épreuves de G1 alors qu'ils ne sont que des régressions.
- **Fragilité.**
  - La reconstitution dépend de la forme syntaxique de la branche G1 (`X = nom(_, _) -> msort(_, _) ; …`) ; un échec
    serait bruyant, ce qui est acceptable.
  - Le jumeau `incompletude_politique_prefere_n2_sous_g1_comme_historique` fixe les liens en dur. Une comparaison
    directe au résultat de `historique` serait plus robuste. C'est sans gravité, car le test voisin le fait déjà.

## 5. Escalades

Aucune. Aucun invariant n'est violé, il n'y a aucune divergence entre l'oracle et le moteur, et je n'ai trouvé aucun
contre-exemple.
