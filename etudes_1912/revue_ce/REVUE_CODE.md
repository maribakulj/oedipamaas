# Revue indépendante : garde-fou C_E (lot 1), harnais KSA-4, outil diagnostic_b5

Rôle : relecteur indépendant (Sonnet). Worktree /home/user/wt-qa1, modifications non commitées. Rien modifié hors de ce fichier et de
mon brouillon /home/user/brouillon/revue_ce/. Références scellées, jeu de qualification et scripts interdits : non ouverts.

## Verdict

Aucun bloquant. Deux points à corriger (robustesse de la commande si K⁻ ne se construit pas ; visibilité de l'alias pertinent dans R),
plusieurs remarques. La garde est conforme au § 3 (cinq cas, textes, ordre), la non-régression est établie, le noyau n'est pas touché.

## Constats

### À corriger

**C1. La commande n'est pas prudente si K⁻ ne peut pas être construit (oedipamaas.pl:775-790, noter_verdict_moins).**
Défaut : ni `alias_refutes:k_sans_alias_refutes/2` ni le `verificateur:verifier/6` sous K⁻ ne sont dans un `catch`. Toute exception
(construction de K⁻, erreur de ressource) traverse l'enveloppe, donc `codage:coder/5`.
Scénario reproduit (/home/user/brouillon/revue_ce/r2.pl) : K en module temporaire (`in_temporary_module`, comme `ksa_k_temporaire`),
témoin inc6_direct, `installer_verdicts` puis `coder` : `permission_error(reference, module, 'tmp-…')` sort de `coder/5`. Dans la commande
(`calcul_noyau_`, oedipamaas.pl:1083-1110 ; le catch de calcul_noyau/7, l. 1082, ne rattrape que `soft(_)`), ce serait un document en `erreur_interne` sans aucun code. Même chemin par `preuves_avant_interruption`
(oedipamaas.pl:1144, `ignore(verifier(...))` n'intercepte pas l'exception, seulement l'échec).
Attendu (SPEC_CE § 3 cas 5, A3 ; consigne de la revue) : le verdict K⁻ de la preuve devient `non_verifie`, le code est qualifié « vérification sans
les alias réfutés incomplète (0 sur N preuves examinées) », jamais une erreur du document ni « aucune des N preuves ». À faire sans avaler
`soft(_)` ni `time_limit_exceeded` (délai doux et garde dure) : ne rattraper que `error(_, _)`, et le dire (message sur la sortie d'erreur, pas de
repli silencieux). Aucun test n'exerce ce chemin : le harnais KSA (ksa_sortie.pl) construit son K⁻ à part, et les tests de la commande utilisent des
K permanents. En production K est un module permanent (`connaissances_k`, `adaptateur_historique`), donc le risque est faible, mais l'exigence est posée.
Piste : l'outil diagnostic_b5/k_moins.pl lit K à l'exécution (`origine_(K0), K0:H`) et fonctionne sur un module temporaire ; la même technique
rendrait alias_refutes.pl indépendant de la permanence de K.

**C2. R peut cacher l'alias pertinent (alias_refutes.pl:73-82 et 134-146 ; docs/USAGES_SORTIE.md).**
Défaut : R = tous les alias réfutés de K, triés, bornés à 10 puis « (+n autres) ». La spécification (§ 3) définit R comme les alias réfutés
pertinents, et n'autorise le repli « tous » qu'« à défaut de pouvoir le restreindre » ; la restriction par composantes d'alias est faisable
(l'implémenteur ne l'a pas tentée, RAPPORT choix 3). E1 exige que « le motif, les relations concernées et leur provenance » restent visibles.
Scénario reproduit (/home/user/brouillon/revue_ce/r6.pl) : inc6_direct + 12 alias réfutés sans rapport (i_c01..i_c12) : la raison liste i_c01..i_c10
puis « (+3 autres) » ; `alias(i_p,i_q)`, le seul alias concerné, est dans les « autres ». Avec un seul alias hors sujet (r5.pl), R mélange l'alias
concerné et un alias sans rapport sans les distinguer. Sur un K réel à nombreux alias réfutés, la raison serait peu utile et trompeuse.
Correction attendue : restreindre R aux alias dont une extrémité est dans une composante d'alias quelconques d'un candidat d'une preuve du code
(ou, au minimum, ne jamais tronquer un alias dont le retrait fait tomber une preuve : mettre les pertinents en tête). À défaut, escalader le choix.

### Remarques

**R1. autre_motif(Texte) n'est pas symétrique (alias_refutes.pl:176-190).** `depend(N, Texte)` et `incomplet(k, N, Texte)` portent R ; `autre_motif(Texte)`
porte la raison complète (M et R). La spécification (§ 5 : `autre_motif(Texte)`) est ambiguë ; les deux rapports le signalent. Cohérent et testé
dans les deux sens, mais à confirmer par l'orchestrateur avant toute autre consommation de ce terme.

**R2. Dérogation aux bornes d'O2 pour f8i (ksa_struct.pl:149-157 ; LISEZMOI KSA-4).** L'amendement § 3.1 impose le motif Q6 (4 feuilles) et dit
« bornes du fragment d'O2 inchangées » (borne 3) : contradiction de la spécification. Le test engineer l'a résolue par une dérogation déclarée pour f8i
seulement (`ksa_bornes_famille/7`). C'est une décision à remonter (pas de l'implémenteur) ; la dérogation est localisée, documentée, et `ksa_bornes/6`
ne change pas (vérifié : f1 à f10 inchangés).

**R3. outils/diagnostic_b5/tests/test_diagnostic_b5.pl:165** : chemin absolu `/home/user/wt-qa1/outils/diagnostic_b5/sortie`. Le test
`sortie_dans_le_depot_refusee` n'échoue (ne lève) que si le dépôt est extrait à cet endroit ; ailleurs il échoue. Utiliser un chemin relatif au fichier
de test. Ces tests (29, passent ici) sont hors du glob `tests/plunit/test_*.pl` de `tests/test_plunit.py` et donc hors de la CI : l'outil n'est pas
couvert par la CI.

**R4. Ordre des opérations avant l'échéance (oedipamaas.pl:775-781).** `alias_refutes(K, [_|_])` (premier calcul : `ouvrir_session`, énumération des alias,
`certainement_distincts`) précède le test `verification_non_commencee`. Passé l'échéance, le premier appel peut encore calculer R. Sans conséquence
mesurée (mémoïsé, nécessaire à la sortie de toute façon) ; à noter, car la spécification dit « passé l'échéance on ne le commence pas ». Le coût sur un
K sans alias réfuté : 1000 appels de `alias_refutes` sur adaptateur_historique = 0,08 s ; négligeable (r4.pl).

**R5. En-tête de sortie_noyau.pl (l. 52-57) et commentaire de exploitabilite/11 (l. 626-628)** : l'énumération des raisons « dans l'ordre de exploitabilite/11 »
ne cite pas « alias réfuté » ; docs/USAGES_SORTIE.md et INTEGRATION_NOYAU.md, eux, sont à jour. Mineur.

**R6. A5 (SPEC_CE § 7) incomplet sur les ensembles générés.** Les codes touchés ne sont comptés que sur la couche C de KSA-3 (0 touché, 4 renforcements restés
sous hypothèses : test engineer). L'outil diagnostic_b5 trouve 163 conclusions `depend` (162 F8 générés + cf_03) mais comme conclusions du noyau, non comme
codes de la sortie ; « toute autre conclusion touchée est rapportée cas par cas » n'est pas fait pour ces 163. L'implémenteur du raccord a déclaré A5 non fait.
À faire par l'orchestrateur (harnais KSA-4 + `ksa_sortie`), ou à déclarer.

**R7. Libellé des textes.** « aucune des 1 preuves rendues » (pluriel pour N = 1) et « (0 sur 1 preuves examinées) » sont littéraux (conformes à la lettre du § 3,
annoncés dans le rapport tests_ce). Cosmétique.

**R8. Étiquette d'instance.** Dans un export `--ksa4`, les instances de f1 à f10 gardent `jeu: "KSA-3"` et seules celles de f8i portent `"KSA-4"` (ksa_export.pl:257) ;
le manifeste dit KSA-4. Cohérent avec « KSA-3 n'est pas réécrit », mais à décider si le lecteur d'un export KSA-4 doit voir un seul libellé.

## Vérifications demandées (résultat)

1. **Conformité § 3** : conforme. Cinq cas dans l'ordre (alias_refutes.pl:176-190 : aucun/alias réfutés absents, `accepte` -> independante_observee, tous
   `rejete([incompatibilites])` -> depend, autre raison -> autre_motif, sinon incomplet). Textes identiques à la spécification (comparés mot à mot :
   sortie_noyau.pl:662-665 et alias_refutes.pl:184-190). Cas 4 avant cas 5, M trié et sans doublon. Jamais « aucune des N preuves » quand une preuve est sans
   verdict ou `non_verifie` (cas 5) : test_garde `ce_a3` (verdicts absents, non_verifie, 1 sur 2, ordre inversé). Exécution des témoins (e2e, r1.pl) :
   inc6_direct, inc6_chemin, inc6_direct_non_vide, f2_l1, l1_trois : etabli, exploitable faux, « aucune des 1 preuves rendues », R avec `alias(i_p,i_q)` et
   `distincts(i_p,i_q,src)` et leurs fondements ; direct_isole, temoin_amnon : non_certifie, sans effet ; temoin_neutre, chemin_sans_arete : exploitable vrai,
   raison inchangée. A2 : deux preuves rendues réellement produites par le noyau (test deux_preuves_independante), exploitabilité inchangée ; non fabriqué.
2. **Ordre des raisons dans exploitabilite/12** : K d'essai, hypothèse non attestée, C_E, clôture postulée, masquage, compilation partielle, code incomplet, document
   incomplet (sortie_noyau.pl:636-658). Conforme ; testé (ce_ordre).
3. **K⁻ non constructible** : voir C1. Le module est construit seulement pour un K permanent.
4. **Échéance** : conforme (noter_verdict_moins : `verification_non_commencee` -> `non_verifie`, appel commencé jamais interrompu, drapeau remis par
   `setup_call_cleanup`) ; test `echeance_passee_aucun_appel_sous_k_moins`. `verification_sautee` n'est pas posé pour K⁻ (le document reste complet) : cohérent avec A3.
5. **L'appel sous K⁻ n'écrase pas le verdict sous K** : conforme (drapeau `verdict_moins_en_cours`, passage par l'enveloppe de mesure seulement) ; vérifié dans
   e2e (verdict K "accepte" conservé, verdict K⁻ séparé) et par le test `le_verdict_sous_k_moins_est_note_sans_ecraser_celui_de_k`. Clé de verdict : l'empreinte de la
   preuve contient notation, graphe, versions et langues, donc pas de collision entre codes.
6. **Non-régression octet pour octet sur K sans alias réfuté** : j'ai rejoué moi-même dump.pl (15 documents JSON, K sans alias réfuté en complet + 10 témoins en
   attestees_seules) sur une extraction de HEAD (`git archive`, /home/user/brouillon/revue_ce/head) et sur le worktree : sha256 identique
   (1278f666…, dump_head.txt / dump_wt.txt). Test engineer : 1136/1136 instances identiques sur sa campagne.
7. **Formes /7 /9 /11 d'exploitabilite et reglage/3 /4** : inchangées (le diff ne modifie que /11, qui délègue à /12 avec `aucun`) ; tests `la_forme_11_delegue_avec_aucun`,
   `les_formes_7_et_9_inchangees`, `la_forme_a_trois_arguments_vaut_deux_listes_vides`. Unités de test_protocole / test_usages / test_usages_spec qui ne demandent pas
   la base : toutes passent (lancées une à une ; voir plus bas).
8. **f1..f10 du générateur** : j'ai recalculé les 30 empreintes de famille (3 graines, tous les indices) sur HEAD et sur le worktree : identiques
   (emp_head.txt = emp_wt.txt). ksa_cas.pl (KSA-3) non modifié, SHA-256 conforme au LISEZMOI (0a3eafa2…).
9. **Attendus des nouveaux tests** : CF-07 vient du tableau de l'amendement ; CF-08 à CF-11 sont écrits dans tests/test_oracle_ksa4_cibles.py (O1 et O2 appelés, aucun moteur
   Prolog) et rejoués ensuite par le noyau : source indépendante. 27 tests passent (plus test_oracle_monde_t2 : 88 passent). Les textes et formes de C_E dans test_garde viennent du § 3.
   Aucun test existant modifié (git status : seuls des fichiers neufs et des modules du harnais).
10. **Données hors dépôt** : aucune donnée générée dans le dépôt ; sorties de l'outil par défaut sous /home/user/donnees/etudes/qb5_2/, sortie dans le dépôt refusée (voir R3 pour le test).
11. **Identifiant de modèle** : aucun dans les fichiers modifiés ou nouveaux (grep) ; la seule occurrence de « Opus » (docs/INTEGRATION_NOYAU.md:575) est antérieure et hors du diff.
12. **satisfaction.pl, verificateur.pl, codage.pl, protocole.pl** : inchangés (git diff vide). semantique_reference/ et tests/oracle/ : inchangés ; semantique_reference/ n'importe rien (indépendance conservée).

## Suites lancées (tests/plunit, LANG=C.UTF-8 LC_ALL=C.UTF-8, une suite par processus, 3 en parallèle ; résultats : /home/user/brouillon/revue_ce/res/)

- 95 suites : 89 passent. Échecs : test_k_iconclass (graines.pl livré absent : /home/user/donnees/k/iconclass_04/graines/…), test_k_verticale (K verticale absent),
  test_lot3_detecteurs_spec, test_protocole, test_usages, test_usages_spec (base absente : requetes_index.pl, setup). Ce sont les 6 attendus ; aucune autre.
- Parmi ces six, j'ai lancé unité par unité celles qui ne demandent pas la base : test_protocole (valide_la_sortie, refuse_les_sorties_mutees, precisions_acceptees,
  precisions_refusees, protocole_1_1, code_de_sortie, options_de_la_commande), test_usages (4 unités), test_usages_spec (11 unités) : toutes passent. Restent non
  exécutables ici : sortie_noyau_rejete, sortie_noyau_1_1, traduction_des_usages, commande_usages, entree_fautive, omis_de_bout_en_bout (CI).
- Suites nouvelles : test_alias_refutes_unitaire (46), test_garde_alias_refutes, test_campagne_a_ksa4_cibles, test_campagne_a_ksa4_f8i : passent. Aussi test_commande_04,
  test_f27_*, test_campagne_a_a2/couche_c, test_codage, test_noyau_04*, test_verificateur_04* : passent.
- outils/diagnostic_b5/tests (29 + 9 sous-tests) : passent.
- pytest tests/ (hors test_plunit.py) : 5 failed et 61 errors, tous dans tests/test_commande_noyau.py (base absente), identiques à l'état avant le travail annoncé par l'implémenteur.
  tests/test_oracle_ksa4_cibles.py (27), test_oracle_monde_t2, tests/mutations, test_mutations_campagne_a : passent (le motif de mutation de sortie_noyau.pl est resté valide).

## Doutes non levés

- Le raccord n'a pas été exécuté de bout en bout sur la commande complète (base absente) ni sur un K compilé réel avec une requête réelle ; vérifié sur des K en mémoire permanents
  et par le rapport de l'implémenteur sur le K compilé synthetique_a/complet (propriétés du module, non une sortie de commande).
- Cache `:- table atteignables/4` de satisfaction.pl jamais aboli (signalé par l'implémenteur, préexistant, sans effet sur C_E car le vérificateur ne l'emploie pas) : à retenir pour QB5-2
  si l'on rejoue la satisfaction sous K⁻ dans une même session. L'outil diagnostic_b5 appelle `oublier_tables` mais pas ce cache : non vérifié.

## Mémoire

Rien à mémoriser.
