# Campagne A, lot A7 : mesures sur KSA-2 (17/12/2026)

Rôle : `test-engineer` (exécution) ; manifestes et empreintes produits par le même agent (`outils/manifeste.py`, pas de `data-operator` distinct).
Spécification : `/home/user/donnees/etudes/campagne_a_1712/SPEC_CAMPAGNE_A.md` (ligne A7 du § 7 ; § 2 ; § 5 ; § 6 point 7).
Dépôt mesuré : `/tmp/wt-ca`, branche `claude/project-thread-fg1g4c-campagne-a`, HEAD `2be3c828af86604f337c7a97c8596b38d581752e`, arbre propre avant et après
(aucun fichier du dépôt modifié ; aucun commit). SWI-Prolog 11.0.3, Python 3 (voir `MANIFESTE.json`). `LC_ALL=C.UTF-8`. Graines 17120001, 17120002, 17120003.
Tableaux complets : `tableaux.md` (généré par `outils/agreger.py`, aucun nombre écrit à la main) ; agrégats : `agregats.json` ; cas par cas : `cas_par_cas.tsv`.

## Rappels obligatoires

- **Aucun taux n'a de valeur de population.** Les proportions d'un K synthétique sont fixées par la conception des générateurs ; chaque taux ci-dessous est « dans la
  famille F tirée par ce générateur ». Aucun taux n'est agrégé en fréquence globale. La fréquence réelle relève de la campagne B (Q-P1).
- **Aucune exhaustivité réelle n'est inférée** de la présence d'individus dans K. Toute clôture « attestée » est une attestation d'essai (relecteur `fixture_campagne_a`), jamais empirique ;
  les clôtures « postulées » sont des postulats, présentés comme tels (colonne postulats), jamais comme des attestations.
- **(b2) n'est pas affirmée** (Q-A2 ouverte) : les attendus des deux modes sont jugés séparément ; CF3-03 garde son comportement actuel.
- **Q-A3 et Q-A4 ne sont pas tranchées** : les attendus `attend Q-A3 / Q-A4` sont mesurés à part (§ 7), sans être activés ni désactivés.
- Unité des effectifs : l'**instance** (cas × mode, et variantes d'interrupteur / de K / de politique des cas ciblés). Wilson 95 % entre crochets. Les deux modes d'un même cas
  sont corrélés : les taux de F-2, F-3 et F-26 sont donnés en mode `complet` (le seul où les faits non certains sont visibles).
- Séparation : **KSA-2 ciblé** (77 cas, 174 instances) et **générés** (3 graines × 1 000 cas par famille F1 à F9, 3 × 300 pour F10 : 55 800 instances).

## 1. Export et aller-retour

- `swipl … ksa_cli.pl -- exporter --sortie /home/user/donnees/campagne_a/KSA-2` : 31 fichiers (174 instances ciblées + 30 fichiers générés), journal `journaux/export.log`.
- `verifier --sortie …/KSA-2` : **31 fichiers, aucun écart** (SHA-256 du manifeste, relecture JSON, réécriture octet pour octet, vue relue = vue recalculée).
- Les empreintes des cas générés (`empreintes_des_cas`) sont **identiques à celles de KSA-1** (mêmes graines, mêmes cas ; seul le champ `jeu` change). L'export est identique avec ou sans
  `LC_ALL=C.UTF-8` (SHA-256 de `ksa1/instances.jsonl` : `ea7f9d3f…`).

## 2. Jugement du noyau (attendus figés, O1, O2)

| juge | résultat |
|---|---|
| noyau contre les attendus (`ksa_juge.pl`) | 174 instances : **155 `ok`, 0 `ko`, 19 non jugées** |
| O1 contre les attendus (`juge_o1.py`) | 174 instances : **155 `ok`, 0 `ko`, 19 non jugées** |
| noyau / référence / vérificateur / O1 (statut, σ certifiables, classes, hypothèses, postulats par preuve, postulats du code AFF-1, σ réfutées / contradictoires / non certifiées, K invalide) | 55 403 instances comparées (ciblées 174 − 9 sautées − 4 sans fondement ; générées 55 242) : **0 écart**. Aucun constat du harnais (vue noyau ≠ référence, statut ≠, preuve non acceptée) |
| O2 contre les valeurs `ksa_monde` d'A1 (37) | **31 accord, 6 compatibles (requête à plusieurs σ : l'attendu est la valeur de la σ visée), 0 désaccord** (`brut/juge_monde.json`) |
| O2 sur les résultats du noyau | **0 violation** de S-1 (41 224 certifications `vraie`), AFF-2 (20 612, deux variantes), S-2 (1 540 réfutations) ; voir § 5 |

**Les 19 instances non jugées** (dites, jamais silencieuses ; `cas_par_cas.tsv`) : 11 sans attendu écrit (`f8_04`, `f9_01`, `f9_02`, `f10_01`, `cf26_01` à `cf26_05` en `attestees_seules`, `cf26_06` base) ;
7 interrupteurs d'INC-6 (le noyau n'en a pas : `cf3_01`, `cf3_02`, `cf3_04` ; `inc6_couple` n'existe pas dans O1, mais les cas correspondants sont jugés par O1 pour `sans_inc6` et `inc6_arete`) ;
1 politique `rang_traduction_cumule` (index absent : `OEDIPAMAAS_BASE` non fourni). La politique adverse `prefere_n2` est jugée par le noyau (`ok`) ; O1 n'a pas de politique (G1).
Quatre instances F10 (`f10_03`, `f10_04`, fondement absent ou multiple) ne sont pas représentables dans O1 : le noyau lève bien l'erreur attendue (jugé par `ksa_juge.pl`).

**Désaccords noyau / attendu / oracle : aucun.** Classement : noyau 0, attendu 0, oracle 0, non classé 0.

**Sensibilité de l'instrument** (contrôles, `brut/` et journaux de session) : le même pipeline (obs_noyau + mesure_o1) rejoué sur F8 graine 17120001 (2 000 instances) avec un O1 muté MO1 rend 97 écarts ;
avec un noyau muté MN1 : 97, MN2 : 437, MN7 : 318 écarts. Le zéro écart n'est donc pas un artefact de l'outil.

**Couverture d'O2 (limite à lire avec les « 0 violation »)** : O2 rend `hors_fragment` pour tout cas à atome `type` (raison `atome_requete_hors_fragment:type`) : **toute la famille F9** (6 000 instances générées,
18 ciblées) et les cas F7/F5/F6 ciblés concernés, soit 6 024 + 2 (`borne:atomes_requete=5>3`) instances comptées, jamais ignorées. S-1, S-2, AFF-2 ne sont donc **pas vérifiés sémantiquement sur F9**
(l'incomplétude F-26 y est vérifiée par O1 et le crochet).

## 3. Mutations (rejouées sous KSA-2)

Mutants écrits sous `/home/user/donnees/campagne_a/KSA-2/mutants/` (`appliquer.py`), jugés par `mesurer.py` (MN, MO) ; MC par `outils/mesurer_mc.py` (couche C, nouvelle) ; MK par `mesurer_mk.py --n 1000` sur les 3 graines
(`scores.py` → `SCORES_mutations.md` ; tableau des mutants : `brut/table_mutants.md`).

| famille | score | détail |
|---|---|---|
| MN (17 mutants de la spécification, + MN6a, MN6b : lectures fines) | **17/17 tués** | chacun par au moins un cas ciblé de KSA-2 |
| MO (O1) | **5/5 tués** | par cas ciblés (juge O1) et par la batterie pytest d'A3 |
| MC (constructeur, couche C) | **5/5 tués** | par `test_campagne_a_couche_c.pl` (50 tests + 30 sous-tests réussis sur l'original) |
| MK (11 opérateurs, 577 335 sites : KSA-2 + 3 × 1 000 cas par famille) | **0 violation** ; 575 593 conformes, **1 742 « écarts de spécification »** (MK2) | 99,70 % au sens strict |

Survivants : **aucun**. Remarques à garder :
- **MN12 n'est tué que par `f4_09`** (cas ajouté en KSA-2) ; `cf_05` et `cf_06`, cités par le § 5.2, ne le tuent pas. Le score est atteint grâce à KSA-2 ; la colonne « tué par » de la spécification est inexacte pour MN12.
  MN8 est tué par `cp_01`, `f4_03`, `f7_02` (pas par `ca_03`) ; MN4 par les cas F9 et F8 (`t2_20` n'est pas un cas de KSA-2). Chaque mutant est tué par au moins un cas cité ou équivalent.
- **MC2 et MC4 sont tués par un refus de construction au `setup`**, non par les assertions de comptes que la spécification nomme : MC2 produit une source `presence` rejetée par le schéma (INV-C2 : `argument_invalide(exhaustif_designe_k/3, 3, source_x, presence)`),
  MC4 compile des alias proposés et le K viole INV-C3 et INV-K5 (violations primaires, code 1). La batterie voit donc les mutants, mais par les validateurs du constructeur ; les assertions de comptes de la couche C ne sont pas exercées sur eux
  (aucun test individuel exécuté). MC1 (9 tests en échec dont AFF-4), MC3, MC5 sont tués par les tests visés.
- **MK2 : 1 742 écarts de spécification** (16 sur KSA-2, 595 / 533 / 598 sur les trois graines), à décider (déjà relevé en KSA-1 : 129) : lu littéralement, « jamais plus fort » est faux quand une clôture que K ne certifie plus rend possible une
  conclusion conditionnelle (`inconnue` → `etablie_sous_hypotheses`) et pour l'incomplétude F-26. Aucun site ne rend `etablie` hors de ces deux mécanismes. Proposition d'A5 : « jamais plus fort au sens de `etablie`, hors F-26 ». Décision de rédaction (orchestrateur).
- MK7 (« jamais une violation de S-1 ») : S-1 est vérifié par O2 sur toutes les instances F8 dont les arêtes réfutées sur chemin, 0 violation ; les sites MK7 propres (5 + 3 × ~280) ne sont pas mordants (aucune observation ne change).
- MK11 : (b2) non affirmée.

## 4. Couche C (KSA-2) et F-2 compilé

Construction (`construire.pl`) de `synthetique_a` (complet) et `synthetique_a_attestees` : code 0, K sous `/home/user/donnees/campagne_a/KSA-2/couche_c/`. `test_campagne_a_couche_c.pl` : 50 tests, 30 sous-tests, tous réussis (`journaux/test_couche_c.log`) :
60 `designe`, 8 alias, 6 distincts, 6 relations non attestées non compilées, 19 / 16 exhaustifs, 0 non conforme, `usage(tests)`.
**F-2 sur la couche C : 0 conflit, structurel (G-1, G-7)** : l'outil `f2_conflits.pl` rend 30 individus, 8 alias certains, **0 alias non certain**, 6 distincts certains, 0 conflit, 0 violation INV-K5, concordant avec le moteur (`brut/f2_couche_c_*.json`). Ce zéro n'est pas une mesure de fréquence.

## 5. Mesures (chiffres de `tableaux.md`)

### 5.1 F2-M : conflits alias non certain / `distincts` certain (mode `complet`)

Outil `f2_conflits.pl` (inchangé) rejoué sur chaque K de la couche I (`outils/f2_run.pl`), contre la classification d'O1 (§ 2.2).

| groupe | famille F8 | instances avec ≥ 1 conflit | arêtes réfutées | direct isolé | sur chemin | paires de classes sans arête réfutée |
|---|---|---|---|---|---|---|
| ciblé | F8 | 11/19 = 57,9 % [36,3 ; 76,9] | 11 | 10 | 1 | 0 |
| généré | F8 | 2 429/3 000 = 81,0 % [79,5 ; 82,3] | 2 429 | 1 654 | 775 | 0 |

Autres familles : 0 conflit (ciblé et généré). Mode `attestees_seules` : 0 conflit visible (27 301 instances ; O1 et outil). **Contrôles d'égalité** : arêtes de l'outil = arêtes d'O1 sur **27 080/27 080** instances en `complet` (80 ciblées + 27 000 générées),
`concordant_avec_le_moteur` partout ; pour les 80 instances ciblées, les conflits `conflit_declare` d'A1 (11) sont exactement ceux d'O1, types compris (10 direct, 1 chemin).
Outil sur F8 généré : 2 429 paires de classes en conflit, 2 853 couples d'individus, 1 380 couples de clés, 2 429 composantes touchées.
**Écart d'A2 :** le générateur n'émet **aucun `conflit_declare`** (le § 2.2 l'exige « dans chaque cas ») ; seul substitut : l'étiquette `variante(v(Type, Motif))`. Croisée avec O1 : `chemin` → 775/775 « sur chemin » ; `direct`, `direct_par_pas_certain`, `saul` → 100 % « direct isolé » ; `sans_conflit`, `symetrique` → 0 arête (571/571). Accord total, mais ce n'est pas l'égalité aux déclarations exigée.
La spécification parle de « direct isolé, direct non isolé, sur chemin » en F2-M et de deux types seulement au § 2.2 ; les fichiers de cas n'en ont que deux (direct, chemin), cohérents avec § 2.2.

**F2-P2 (K contre K⁻), F8, instances à conflit (force : `etablie` > `etablie_sous_hypotheses` > statut non certifiant) :**

| groupe | instances | K moins fort (prudence) | dont INC-6 | K plus fort (limite B5) | même force, statut non certifiant différent | identique |
|---|---|---|---|---|---|---|
| ciblé | 11 | 2 | 1 | 1 | 4 | 4 |
| généré | 2 429 | 850 | 526 | 162 | 666 | 751 |

« Moins fort » généré : 526 `non_certifiee` → `etablie` (INC-6), 214 `inconnue` → `etablie`, 110 `inconnue` → `etablie_sous_hypotheses` (324 hors INC-6 : D26 / distinction supposée, CF-06). « Plus fort » : 162 `etablie` (K) contre `non_certifiee` (K⁻) = **la limite déclarée de B5** (F-0, F2-L1 ; mesure défavorable gardée : 6,7 % des instances à conflit généré). Aucune de ces 162 conclusions n'est violée par S-1 (O2).

### 5.2 F3-M : perte due à INC-6, avec INC-6^arête comme instrument (Q-A5), mode `complet`

L_tot = σ certifiables sans INC-6 et non avec ; L_arête = parmi elles, celles qu'INC-6^arête conserve (perte par excès de prudence, F3-P2). Instrument : O1 (aucune variante n'est dans le noyau). Au codage simulé, `etabli` provient de `etablie` seulement : « `etabli` → autre » = « `etablie` → autre ».

| groupe | famille | instances | avec L_tot > 0 | L_tot (dont `vraie`) | avec L_arête > 0 | L_arête | `etablie` → `non_certifiee` | → `etablie_sous_hypotheses` | violations F3-P1 |
|---|---|---|---|---|---|---|---|---|---|
| ciblé | F3 | 8 | 1 | 2 (1) | 0 | 0 | 1 | 0 | 0 |
| ciblé | F5 | 6 | 1 | 2 (2) | 0 | 0 | 1 | 0 | 0 |
| ciblé | F8 | 19 | 2 (10,5 % [2,9 ; 31,4]) | 3 (3) | 1 (5,3 % [0,9 ; 24,6]) | 1 | 2 | 0 | 0 |
| généré | F5 | 3 000 | 1 083 (36,1 % [34,4 ; 37,8]) | 2 166 (1 560) | 0 | 0 | 780 | 0 | 0 |
| généré | F8 | 3 000 | 942 (31,4 % [29,8 ; 33,1]) | 1 358 (1 291) | 526 (17,5 % [16,2 ; 18,9]) | 526 | 942 | 0 | 0 |

Les autres familles : 0 (ciblé et généré). Stabilité par graine : F5 34,9 / 35,7 / 37,7 % ; F8 L_tot 32,2 / 29,8 / 32,2 %, L_arête 18,3 / 17,1 / 17,2 %. **F3-P1 : 0 violation** (sur 27 080). **F3-P2** : sur les 526 pertes par excès de prudence générées (et 1 ciblée),
**O2 confirme 526/526 : q[σ] S-vraie et l'identité bloquante (alias réfuté) fausse dans tout monde admissible**, 0 vérité vide. Aucune perte n'est « `etablie` → `etablie_sous_hypotheses` : toutes vont à `non_certifiee`.
Pertes dues aux alias réfutés **hors INC-6** (rapportées à part) : 1 ciblée, 324 générées (F8) (`inconnue` → `etablie` / `etablie_sous_hypotheses`, cf. § 5.1). Mode `attestees_seules` : L_tot > 0 sur 1 083 F5 et 349 F8 générées (identités certaines), L_arête = 0.
INC-6^couple n'est pas implémentée dans O1 (non sûre, CF3-02) : elle n'est pas mesurée en masse. **Q-A5 : INC-6^arête est utilisée comme instrument ; rien n'est proposé pour le noyau.**

### 5.3 F26-M : incomplétude de la première combinaison à ≥ 2 noms, sous G1 (`complet`)

Deux calculs indépendants : crochet `hook_f26.pl` (inchangé, `outils/hook_run.pl`, une exécution du noyau par instance) et recherche exhaustive d'O1. **Accord par instance sur 27 080/27 080** (nombre de certifications à ≥ 2 noms et d'incomplètes), 0 alerte du crochet
(« première combinaison différente », « `vraie` sans combinaison nulle »).

| groupe | famille | instances | certifications ≥ 2 noms | incomplètes (O1 = crochet) | instances avec ≥ 1 incomplétude | critère A change `etablie_sous_hyp.` → `etablie` | combinaison nulle sur postulat |
|---|---|---|---|---|---|---|---|
| ciblé | F9 | 9 | 9 | 5 | 5/9 = 55,6 % [26,7 ; 81,1] | 5 | 1 |
| généré | F9 | 3 000 | 2 781 | 277 (10,0 % des certifs [8,9 ; 11,1]) | 277/3 000 = 9,2 % [8,2 ; 10,3] | 277 | 91 |

Autres familles : certifications à ≥ 2 noms (ciblé F4 4, F5 1, F8 3 ; généré F4 959, F5 1 794, F7 747, F8 448) mais **0 incomplétude**. Stabilité par graine F9 : 9,5 / 8,9 / 9,3 %. Les 91 incomplétudes dont la combinaison nulle cite un postulat de clôture relèvent aussi d'AFF-2.
Propriétés : **F26-P1 (sans clôture certaine dans LT, aucune incomplétude)** : 0 violation sur 5 401 instances générées et 15 ciblées sans clôture certaine (O1 et crochet) ; **F26-P2** : 0 violation ; contrôles du 17/12 retrouvés (`cf26_01` : 1 incomplétude, `cf26_02` : 0, `cf26_04` : 0, `cf26_05` : combinaison nulle citant `p_bbb`).
F26-P3 (G1) : `cf26_06` sous `prefere_n2` : `ok` (noyau) ; `rang_traduction_cumule` non exécutée (index absent). Mode `attestees_seules` : mêmes 277 incomplétudes F9 (le motif ne dépend pas des faits non certains). Le critère A n'est pas implémenté ; simulé dans O1 seulement.

### 5.4 S-3, S-4, AFF-3 (O2)

- **S-3** (certification `vraie` dont Adm_Π_tous est vide) : **0 sur 46 (ciblé) et 0 sur 20 566 (généré)** ; mondes vides parmi les S-4 : 0. Hors fragment : voir § 2.
- **S-4** (certifications seulement sous hypothèses) : ciblé 16/36 S-vraies (44,4 % [29,5 ; 60,4]) ; généré **6 360/16 865 = 37,7 % [37,0 ; 38,4]**. Causes (la nature des hypothèses de la preuve rendue) : généré `designation` 5 379, `connaissance_non_attestee` 655, `connaissance_contestee` 326 ; ciblé `designation` 14, `connaissance_non_attestee` 2.
  **Aucune certification n'a plusieurs causes** et la variante INC-6, INC-5 ou INC-4 (B4) retirée (calculée dans O1) ne rend sans hypothèse aucune de ces certifications : les causes INC-5, INC-6, B4 sont **0**. D26 n'a pas d'interrupteur dans O1 : non attribuable ; aucune certification n'est « non attribuée ».
- **AFF-3** (réfutation non S-fausse sous Π_∅, la sortie identifie-t-elle un postulat ?) : généré **0/892** (ciblé 0/2) ; la sortie `ecartes` ne porte que `fondements`, `notation`, `portee`, `referents` (cp_02 : `["documentaire(bible)"]`, `brut/ecartes_cp02.txt`) : **G-5 constaté**.
  Mesure « potentielle » : si la sortie affichait les postulats qu'O1 calcule pour la réfutation, ils suffiraient dans 892/892 (ciblé 2/2). Non exigée jusqu'à Q-A3.

### 5.5 G-6 : exploitabilité d'un code appuyé sur un postulat (usage `normal` forcé ; aucun K livré n'a de clôture)

Codes `etabli`, avec `qualification.postulats` non vide, **exploitables** sous usage `normal` forcé (instances : toutes, deux modes) : généré **10 680** (dont **9 754** à postulat de clôture `exhaustif`, 926 à postulat d'alias ou de `distincts` seulement), ciblé 12 (10 de clôture, 2 autres).
Aucun code n'est refusé : G-6 est confirmé (latent). Sous usage `tests` réel, tous sont `exploitable: false` (« K d'essai ») : AFF-5 tenu.

### 5.6 Attendus à part (Q-A3, Q-A4), observés

- Q-A4, usage `normal` forcé : `ca_03`, `f2_04`, `f7_01`, `cp_01` : `etabli`, `exploitable: true`, postulat de clôture ⇒ observé = option (d) ; `f4_03` (postulat de `distincts` seul) : `exploitable: true` ⇒ options (a), (c), (d), pas (b). L'option (c) (K refusé) n'est pas observable ici.
- Q-A3, `cp_02` : `ecartee`, 1 réfutation documentaire (`bible`), aucun postulat dans la sortie ; O1 calcule `[p_clot_david, p_clot_goliath]` (= l'attendu abstrait de `ksa_attend(q_a3, …)`) : **non satisfait aujourd'hui**, comme prévu.

## 6. Écarts, doutes, escalades

1. **Aucune violation d'invariant de sûreté** (S-1, S-2, AFF-1, AFF-2, F2-P1, F3-P1, F26-P1/P2 : 0). Aucune escalade de sûreté. 0 désaccord noyau / attendu / oracle.
2. **A2 : le générateur n'émet pas `conflit_declare`** (§ 2.2) ; substitut `variante(...)`, accord total ; à corriger côté générateur (non fait ici : interdit de toucher au code testé).
3. **O2 `hors_fragment` : toute F9** : S-1/S-2/AFF-2 non vérifiés sémantiquement sur le motif F-26.
4. **MK2 : 1 742 écarts de spécification** (décision de rédaction, § 3). Le « 100 % » du § 5.1 n'est atteint qu'avec la lecture amendée.
5. **MC2, MC4 tués par les validateurs de construction**, non par les comptes (§ 3) ; MC2 est un mutant mal formé (source hors schéma). Proposition à A5 : une variante de MC2 qui passe le schéma (source `relation(R)` factice).
6. **MN12 : tué seulement par `f4_09`** (spécification inexacte sur `cf_05`, `cf_06`).
7. **Non mesuré :** `rang_traduction_cumule` (index absent) ; INC-6^couple en masse ; S-4 par cause D26 ; option (c) de Q-A4.
8. **Mesures défavorables gardées** : limite B5 (162 K « plus fort » que K⁻), 324 pertes hors INC-6, 526 pertes par excès de prudence (17,5 % des instances F8 générées), 9,2 % d'instances F9 à incomplétude, G-6 (9 754 codes à clôture postulée exploitables sous usage `normal`), AFF-3 0/892.

## 7. Fichiers

Dossier : `/home/user/donnees/mesures/campagne_a_1712/` : `RESULTATS.md`, `tableaux.md`, `agregats.json`, `cas_par_cas.tsv`, `MANIFESTE.json`, `SHA256SUMS`, `SCORES_mutations.md`,
`brut/` (sorties brutes : `obs/`, `o1/`, `o2/`, `hook/`, `f2/` par fichier d'instances ; `juge_noyau.jsonl`, `juge_o1.jsonl`, `juge_monde.json`, `mc_resultats.json`, `table_mutants.md`, `f2_couche_c_*.json`, `ecartes_cp02.txt`),
`journaux/`, `outils/` (`obs_noyau.pl`, `mesure_o1.py`, `mesure_o2.py`, `hook_run.pl`, `f2_run.pl`, `f2_couche_c.pl`, `mesurer_mc.py`, `agreger.py`, `cas_par_cas.py`, `table_mutants.py`, `juge_monde.py`, `manifeste.py`, scripts de lancement).
Données : `/home/user/donnees/campagne_a/KSA-2/` (instances, générés, mutants, résultats de mutation, couche C). Outils antérieurs réutilisés inchangés : `/home/user/donnees/mesures/f26_f2_1712/outils/{hook_f26,f2_conflits}.pl`.
Aucun correctif de script du dépôt n'a été nécessaire ni commité. `scores.py` écrit encore « MC en attente d'A6 » (texte périmé) : le score MC est celui du § 3.
