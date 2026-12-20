# KSA-3 : cas ciblés de la campagne A (lot A1, version KSA-3 du 19/12 ; KSA-2 du 17/12)

Source : `SPEC_CAMPAGNE_A.md` (§ 2.5, § 3.1, § 3.2, § 7 ligne A1). Fichier : `ksa_cas.pl` (données seulement, chargeable
par `swipl -g halt ksa_cas.pl`). Les attendus sont écrits à la main d'après le contrat (`docs/NOYAU_0_4.md`,
`docs/POLITIQUE_PREFERENCE.md`, la spécification de campagne), **avant** toute exécution du noyau, de la référence ou de l'oracle.
Un attendu ne change jamais d'après une sortie : un désaccord est escaladé ; une correction justifiée par le texte du contrat
crée une version nouvelle (§ 3.3 de la spécification : l'ancienne reste). Q-A1 (c) : couche I, constructeur inchangé (couche I seulement : la couche C suit Q-A1 (a) depuis KSA-3).

## KSA-4 (20/12) : CF-07 à CF-13 et la famille f8i

Spécification : `AMENDEMENT_CAMPAGNE_A_V2.md` (arbitrages du 20/12), § 2.5 (CF-07 à CF-11), § 3.1 (famille F8i), § 3.3 (versionnage) ; revue sémantique du 20/12 pour CF-12 et CF-13 (formes X1 et X2). **KSA-4 = KSA-3 + F8i** (mêmes graines) :
KSA-3 n'est ni régénéré ni réécrit, garde son nom, son fichier `ksa_cas.pl` (SHA-256 `0a3eafa2d036a64cc171a511ba11a83655fd1c95b14d0de453bf8b4a7e120a67`, **77 cas**, non modifié) et ses mesures.

- **Les sept cas ciblés** sont dans un fichier **séparé**, `ksa_cas_ksa4.pl` (module chargé `ksa_cas_ksa4`, chargeur `campagne_a/ksa_cas4.pl`). Raison : `test_campagne_a_a2.pl` impose les 77 cas de
  `ksa_cas.pl` et les empreintes de KSA-3 ; les ajouter à ce fichier changerait KSA-3. CF-07 `cf_07`, CF-08 `cf_08`, CF-09 `cf_09` (famille f8i), CF-10 `cf_10` (`l1_trois`, famille f8), CF-11 `cf_11`
  (`chemin_sans_arete`, famille f8). Chaque cas donne ses attendus en `complet` (K), sous K⁻ (variante `k_cfNN_sans_arete` : K moins les arêtes réfutées) et en `attestees_seules` ;
  `ksa_c_e/2` dit si la garde C_E doit marquer le code (oui pour CF-07 à CF-10, non pour CF-11, CF-12 et CF-13 : limites non couvertes, déclarées).
  **CF-12** `cf_12` (famille f8i, forme **X1** : `p ~ m ~ q`, `distincts(p, q)`, aucune arête réfutée, K = K⁻, `etablie` à vérité vide : O2, 0 monde) et **CF-13** `cf_13` (famille f8, forme **X2** : F2-L1 plus le chemin
  parallèle `x ~ m ~ n ~ y`, `distincts(x, n)` ; K⁻ perd l'arête (i, j), garde le chemin et reste `etablie` ; 27 mondes) : attendus d'O1 et d'O2 (`tests/test_oracle_ksa4_cibles.py`), jamais du noyau seul ;
  l'attendu de la garde y est « sans effet » (L-INC6, limite déclarée non couverte).
- **Origine des attendus.** CF-07 : le tableau de l'amendement (`etablie` sous K, `non_certifiee` sous K⁻, O2 : 0 monde admissible). CF-08 à CF-13 (« à rejouer » ; CF-12 et CF-13 : la revue du 20/12) : fixés après confrontation aux oracles O1
  (`tests/oracle/oracle_noyau_04.py`) et O2 (`tests/oracle/oracle_monde_t2.py`), par `tests/test_oracle_ksa4_cibles.py`, **jamais d'après la seule sortie du noyau**. Le noyau, la référence et le vérificateur
  s'accordent avec O1 et O2 sur les sept cas (`tests/plunit/test_campagne_a_ksa4_cibles.pl`) : aucune escalade.
- **La famille f8i** (`campagne_a/ksa_gen.pl`, `gen(f8i, …)`) : trois clés closes (ABEL sur {i_a, i_p}, CAIN sur {i_a, i_q}, SETH sur {i_a} ou {i_a, i_r}), un conflit entre individus propres
  (direct isolé, direct par un pas certain, sur chemin, non vide, ou témoin sans conflit), **ou un chemin réfuté sans arête réfutée** (variante `chemin_sans_arete`, forme X1 : `p ~ m ~ q`, `distincts(p, q)`, aucun
  `conflit_declare/3`) **ou à côté d'une arête réfutée** (variante `chemin_parallele`, forme X2 : le chemin de CF-09 plus `p ~ u ~ q`, `distincts(p, q)` ; la seconde entité est close sur {i_a} seul : six individus au plus), requête à deux variables (motif Q6) ou à une variable (motif CF-01), `conflit_declare/3` comme F8.
  Poids des variantes (sept, chacune >= 5 %) : direct 15, direct par un pas certain 12, chemin 13, non vide 12, sans conflit 12, X1 18, X2 18. **L'ajout d'X1 et d'X2 change les cas de f8i** (KSA-4 non publié) : aucune empreinte de f8i n'est figée ;
  la première version de f8i (cinq variantes, jamais publiée) est remplacée. 1 000 cas par graine ; f1 à f10 ne changent pas (30 empreintes de famille vérifiées par `test_campagne_a_ksa4_f8i.pl`, tous les indices).
  **Dérogation déclarée** : le motif Q6 a quatre feuilles et la borne des atomes de requête de § 3.1 en compte trois ; l'amendement impose le motif et dit « bornes du fragment d'O2 inchangées ».
  `ksa_struct:ksa_bornes_famille/7` retire ce seul dépassement (`depasse(atomes_de_requete, 4, 3)`) pour f8i ; `ksa_bornes/6` ne change pas ; O2 est appelé avec `atomes_requete = 4` pour Q6. À confirmer.
- **Le juge** (`ksa_juge:ksa_ecart_k_k_moins/2`) classe un écart « K plus fort que K⁻ » selon la famille : `l_inc6` (f8i), `limite_b5` (f8), `hors_limite_declaree` (autre : escalade).
  Il range **à part** la limite L-INC6 **non couverte** : `limite_non_couverte(l_inc6, x1 | x2, etablie)` = famille f8i, mode `complet`, `etablie` sous K et sous K⁻, un chemin réfuté qui reste dans K⁻ (X1 : aucune arête réfutée, K = K⁻ ; X2 : une
  arête réfutée à côté) et une **vérité vide** (`ksa_struct:ksa_verite_vide_structurelle/3`, lecture structurelle d'Adm : K et graphe). Ce critère de vacuité est confronté à O2 sur des cas générés par `tests/test_oracle_ksa4_f8i.py`.
- **L'étiquette et la CLI** : `ksa_cli.pl --ksa4` (ou `--familles` avec f8i) produit un export étiqueté `KSA-4` (champ `jeu`, manifeste avec `jeu_anterieur` KSA-3 puis KSA-2 et KSA-1) ; sans option, l'export reste KSA-3.
  `ksa_gen:ksa_familles/1` reste f1 à f10 ; `ksa_familles_ksa4/1` y ajoute f8i. Les cas générés ne sont jamais conservés dans le dépôt (données sous `/home/user/donnees/`).

## De KSA-2 à KSA-3 (19/12)

Le jeu se nomme **KSA-3** depuis que des attendus de la couche C ont été modifiés (§ 3.3 de la spécification de campagne : un attendu modifié donne une version nouvelle). Motif : la décision
de la propriétaire du 19/12, **Q-A1 (a)** (`SPEC_QA1.md`, règles Q1-1 à Q1-5) : le constructeur émet en mode `complet` les alias et distinctions d'individus **proposés ou contestés**,
avec le fondement `hypothese(connaissance_non_attestee | connaissance_contestee, …)` ; rien ne change en `attestees_seules` (Q1-2) ; une relation rejetée n'est jamais compilée (Q1-3) ;
un alias non certain entre deux individus certainement distincts est admis (Q1-4 : conflit F-2 conservé dans K). Les attendus de KSA-2, écrits sous G-1, sont réécrits **d'après la spécification et
les statuts des relations de la configuration** (8 alias attestés, 2 proposés, 2 contestés ; 6 distinctions attestées, 2 proposées ; aucune rejetée), jamais d'après une sortie. La couche I
(les 77 cas, leurs attendus) est **inchangée**. **KSA-2** reste identifiable : SHA-256 de son `ksa_cas.pl` `ec035818d097de8055a957a963c4e6df725f5066fbaccaae30dd197cd6a6084e`
(`version_jeu_anterieure/3`, première clause ; la clause de KSA-1 suit), et ses mesures restent sous `/home/user/donnees/campagne_a/KSA-2/` (non modifiées) ; les nouvelles sortent sous `.../KSA-3/`.

| attendu (couche C) | ancien (KSA-2, G-1) | nouveau (KSA-3, Q-A1 (a)) |
|---|---|---|
| `compiler_alias`, `complet` | 8 | **12** (8 attestés + 2 proposés + 2 contestés) |
| `compiler_alias`, `attestees_seules` | 8 | 8 |
| `compiler_distincts`, `complet` | 6 | **8** (6 attestées + 2 proposées) |
| `compiler_distincts`, `attestees_seules` | 6 | 6 |
| `compiler_alias_non_certains`, `complet` / `attestees_seules` | (n'existait pas) | **4** / 0 |
| `compiler_distincts_non_certains`, `complet` / `attestees_seules` | (n'existait pas) | **2** / 0 |
| `compiler_relations_d_individus_non_attestees` | 6 / 6 | 6 / 6 (sens inchangé, Q1-5) |
| conflits F-2 compilés, `complet` / `attestees_seules` | 0 / 0 (zéro structurel, G-1, G-7) | **3** / 0 (= les 3 conflits déclarés : 2 directs, 1 sur chemin) |
| vue croisée I/C, `complet` (et configuration négative) | alias et distinctions attestés seulement | + 2 alias `hypothese(connaissance_non_attestee)`, 2 alias `hypothese(connaissance_contestee)`, 2 distinctions `hypothese(connaissance_non_attestee)` |
| vue croisée I/C, `attestees_seules` | inchangée | inchangée |

Les anciens attendus restent en trace : `ksa_c_attendu_ancien/4` et `ksa_c_vue_ancien/2` (motif « REQUALIFIÉ (Q-A1 (a), 19/12). ANCIEN ATTENDU : … »), ainsi que dans les commentaires des tests
`tests/plunit/test_campagne_a_couche_c.pl`. Règles citées : `q1_1`, `q1_2`, `q1_4`, `q1_5` (`ksa_regle/3` ; `g1` et `g7` gardées en trace, requalifiées). Les désignations non attestées restent hors
de portée (Q1-6, G-3). Les configurations de la couche C gardent la version `ksa_2` de leurs jugements et postulats d'essai (c'est une donnée du code, non modifiée ici). Les étiquettes `KSA-3` portent :
`version_jeu/2`, le K de la campagne (`ksa(KSA-3, …)`), le champ `jeu` de l'export (avec `jeu_anterieur` : KSA-2 puis KSA-1). Un test dédié de la construction non attestée :
`tests/plunit/test_k_individus_non_attestes.pl`.

## De KSA-1 à KSA-2 (17/12)

Le jeu se nomme **KSA-2** depuis que des attendus ont été modifiés (adjudication INV-X2 de la couche C, ci-dessous) et qu'un cas a été ajouté (`f4_09`) : § 3.3 de la
spécification de campagne. **KSA-1** reste identifiable : c'est le fichier `ksa_cas.pl` du commit du lot A1 (SHA-256
`654005bd12a51b2fc9e9549f44db41d14e7fee38d7cba66909eb14cfed8fdca9`, aussi dans `version_jeu_anterieure/3` et dans le champ `jeu_anterieur` du manifeste d'export) ;
les anciens attendus sont conservés en trace (`ksa_c_attendu_ancien/4`, `ksa_c_cloture_inv_x2/5`) ; les données et mesures déjà produites restent sous
`/home/user/donnees/campagne_a/KSA-1/` (archive de KSA-1, non modifiée) ; les nouvelles sortent sous `.../KSA-2/`. L'étiquette est portée par `version_jeu/2`, le K de la
campagne (`ksa(KSA-2, …)`), les manifestes et le champ `jeu` de l'export, les configurations de la couche C (version `ksa_2` des jugements et postulats d'essai) et les
scripts de mesure. Les noms de format (`KSA-export-1`) et de dossier (`ksa1/`) ne changent pas : ils nomment le format et le genre de source, non le jeu.

**`f4_09`** (nouveau) : le séparateur du mutant MN12 proposé par le lot A5 (`tests/mutations/cas_proposes.pl`, `mn12_alias_pendant`). K : ALPHA clos sur i_a, BETA clos sur i_b,
`distincts(i_x, i_y)` certain, alias seulement proposés (i_a, i_x) et (i_b, i_y) ; requête `meme(x, y)` entre les entités ALPHA et BETA. Attendu **déduit du contrat** (§ 6 : chaque couple de
candidats certainement distincts « aux alias certains près » ; ici le couple (i_a, i_b) ne l'est pas, les alias qui joignent i_a à i_x et i_b à i_y n'étant pas certains)
avant toute lecture d'une sortie : pas de réfutation documentaire, pas d'appui positif de `meme` (deux entités sans coréférence) : **`inconnue`**, sans hypothèse, dans les
deux modes. Déduction sans ambiguïté, rien de non déductible.

## Effectifs (77 cas, § 3.1)

f1 : 8 · f2 : 6 · f3 : 8 · f4 : 9 · f5 : 6 · f6 : 6 · f7 : 8 · f8 : 12 · f9 : 8 · f10 : 6. Les 31 cas du § 2.5 sont repris sous leurs
identifiants (`ca_01` à `ca_08`, `ch_01` à `ch_03`, `ci_01`, `ci_02`, `cf_01` à `cf_06`, `cf3_01` à `cf3_04`, `cp_01`, `cp_02`,
`cf26_01` à `cf26_06`) ; les 46 autres s'appellent `f<famille>_<n>` (dont `f4_09`, ajouté en KSA-2). Rattachement : `ca_07`, `ca_08` en f10 ; `ca_02` en f1 ; `cf3_03` en f3 ;
`cf3_04` en f5 ; `cf3_01`, `cf3_02` en f8 ; `ca_03` à `ca_06`, `cp_01`, `cp_02` en f7.

## Format

- `ksa_k(Nom, Faits)`, `ksa_k_variante(Nom, Base, Retirer, Ajouter)` : un K de la couche I. Marques : `att(F, Ref)`, `post(Id, F, Ref)`,
  `prop(F, Ref)`, `cont(F, Ref)`, avec `F` parmi `designe(L,Cle,I)`, `alias(I1,I2)`, `distincts(I1,I2,Src)`, `exhaustif(designe(L,Cle))`
  (et, pour F7 et F9, `sens`, `sous`, `exhaustif(sens(…))`). `Ref` est un atome propre à l'espace du K ; la provenance complète est
  `ksa_prov(Ref, Prov)` (`prov(essai_campagne_a, relecteur(fixture_campagne_a), Ref)`) et, pour `cont`, `ksa_prov_conteste/2` (deux
  jugements `j(Ref,1)`, `j(Ref,2)`). Le module de K du lot A2 lit ces deux prédicats. Marques de K invalide : `sans_fondement(F)`,
  `multi_fondement(F, [Marque, Marque|_])`. Métadonnée : `conflit_declare(U, V, direct | chemin)` dans la liste des faits (U, V : l'arête d'alias
  non certaine réfutée ; `direct` = conflit direct isolé ; `chemin` = non isolé, § 2.2). Question : la spécification emploie parfois « direct non
  isolé » comme troisième catégorie (F2-M) ; ce fichier n'en a que deux, d'après la définition de § 2.2.
- `ksa_graphe/2`, `ksa_requete/2` : graphe et requête au format de `cas_0_4.pl`. `ksa_cas(Id, Famille, K, LT, LQ, Graphe, Requete, Attendus, Notes)`.
- `attendu(Cond, Statut, Hypotheses, Postulats, Details, Regles)`. `Cond` : `mode(M)` ou `modes([M1, M2])` (même attendu dans les deux
  modes), plus au besoin `k(Variante)`, `graphe(Nom)`, `inc(sans_inc6 | inc6_arete | inc6_couple)`, `politique(P)`. `Statut` : un statut du noyau, ou
  `erreur(Terme)` (forme `error(Terme, _)`). `Hypotheses` : liste triée, `sans_objet`, ou `non_vides`. Une hypothèse `connaissance(Fait, Ref)`
  se lit `connaissance(Fait, Prov(Ref), conditions(L, essai))`. `Postulats` : liste triée (`qualification.postulats`, AFF-1). `Details` :
  `refutation(documentaire(Src))`, `incompletude(N)`, `combinaison_nulle(…)`, `existence_certification(oui)`.
- `Regles` : codes résolus par `ksa_regle(Code, Document, Paragraphe)` (en bas du fichier). Chaque attendu en cite au moins un.
- `ksa_monde(Id, pi_tous | pi_vide, vrai | faux | contingent | vide)` : valeur sémantique attendue pour O2 (§ 2.0), quand elle se déduit à la main ;
  un cas `vide` est une vérité vide (S-3).
- `ksa_question_ouverte(q_a2, cf3_03, …)` (depuis le 19/12 : différence légitime, Q-A2 (a)) ; `ksa_attend(q_a3, Id, …)` et `ksa_attend(q_a4, Id, [option(a|b|c|d, …)])` : attendus écrits à
  part, **à activer après décision, jamais désactivés** (affichage des postulats dans les réfutations ; exploitabilité sous usage `normal` forcé).

## Couche C (§ 3.2)

La section finale fixe la composition de `k_synthetique_a` (30 individus, 12 alias, 8 distinctions, 17 déclarations de clôture, toutes conformes à INV-X2 depuis
l'adjudication du 17/12 ; les 2 non conformes sont dans la configuration négative `synthetique_a_inv_x2`, § « Adjudication du 17/12 » ci-dessous ; 4 groupes d'homonymes, 2 clés lemmes à choisir par A6) et en déduit les attendus : `ksa_c_attendu/4` (comptes par mode :
`compiler_designe` 60, `compiler_alias` 12 en `complet` et 8 en `attestees_seules`, `compiler_distincts` 8 et 6, `compiler_alias_non_certains` 4 et 0, `compiler_distincts_non_certains` 2 et 0, non attestées 6 (KSA-3, Q-A1 (a) ; KSA-2 : 8 et 6), exhaustifs 19 en `complet` et 16 en `attestees_seules` (un fait par source, adjudication du 17/12),
non conformes 0, `cle_ambigue_k` 6, **conflits F-2 compilés 3 en `complet` (les conflits déclarés), 0 en `attestees_seules`** (KSA-2 : zéro structurel, G-1, G-7), 3 conflits déclarés), les fondements des
clôtures (`ksa_c_fondement_attendu/4`, AFF-4), `usage(tests)` et non-exploitabilité (AFF-5), la vue attendue (`ksa_c_vue/3`) pour le contrôle croisé I/C.

## À relire (attendu écrit, avec une lecture ou une hypothèse) : `ksa_a_relire/2`

`f4_06` (liste complète des hypothèses) ; `ch_03` (clé de « Pâris » = `PARIS`, d'après la spécification) ; `cf3_04` (« sous toutes les variantes » contredit
MN2 : lu comme les variantes qui gardent INC-6 ; sans INC-6, `etablie`) ; `f10_03`, `f10_04` (forme `error(fondement_absent(F), _)`).

## Attendus non déductibles : `ksa_non_deductible/2`

1. `f4_07` : effet d'un `distincts` non certain sur une requête qui porte `distincts(x, y)` (hypothèse de connaissance, `distinction_supposee`, rien ?) :
   aucun attendu écrit pour cette requête ; la requête par nom seul est écrite (aucune règle ne lit un fait non certain, § 2.0).
2. `cf26_01` (et `cf26_04`, `cf26_05`, `f9_02`) : hypothèses exactes de la preuve rendue : non fixées ; attendu limité au statut, à la non-vacuité, aux
   postulats (`cf26_05` : `[p_aaa]` d'après le rangement du § 6.1 bis) et au compte d'incompletudes.
3. ~~Couche C : le champ du manifeste qui « compte les deux sources » ; la définition du compteur `compiler_exhaustifs_designation`~~ : **résolu le 17/12** (lot A6 bis, après le
   correctif G-8) : se déduit du contrat, voir ci-dessous (19 / 16). Ancienne lecture (17 / 14, par couple langue-clé) conservée en trace : `ksa_c_attendu_ancien/4`.

## Adjudication du 17/12 (lot A6 bis) : la couche C se scinde en deux

**Décision de l'orchestrateur**, fondée sur le contrat et non sur la sortie du moteur. `SPECIFICATION_K.md` : une liste déclarée différente de l'inventaire compilé viole
INV-X2 (« le fait n'est pas compilé et la violation est rapportée ») ; cette violation est **primaire** (`valider.pl` ; test existant `x2_une_liste_declaree_differente`) ;
« un K qui a une violation primaire n'est pas chargeable » (§ 6.3, précision du 29/11). L'attendu de A1 (construction code 0, K chargeable, 2 clôtures non conformes
comptées) contredisait donc le contrat. Correction :

1. **Configuration principale** `synthetique_a` (et `synthetique_a_attestees`), sans les deux `rd` non conformes (fr GAUDRIC [i23], en SOLENN [i18, i19]) ni leurs jugements
   (retirés de `jugements_synthetique_a.pl`) : 17 déclarations (11 `rd` + 8 `rp` ; 6 attestées, 6 postulées, 2 par les deux, 3 proposées), **0** non conforme ; construction code 0 ; le K se charge.
2. **Configuration négative** `synthetique_a_inv_x2` (mode `complet`, jugements : `jugements_synthetique_a_inv_x2.pl`) : la précédente configuration complète, avec les deux `rd` non conformes.
   Attendus (`ksa_c_attendu_inv_x2/3`) : construction code 1 ; exactement deux violations INV-X2 primaires, sur ces deux relations (`declares` / `compiles` : [i23] / [i23, i24] ; [i18, i19] / [i18]) ;
   `compiler_exhaustivites_designation_non_conformes` = 2 ; aucun `exhaustif_designe_k` pour fr GAUDRIC ni en SOLENN ; le chargeur du noyau refuse le K
   (`error(k_lecture('INV-C3', violations, k_non_chargeable(primaires(2), derivees(0))), _)`).
3. **Compteurs** de la configuration principale réécrits : `compiler_exhaustivites_designation_non_conformes` 2 -> 0 ; « dix-neuf déclarations de clôture » -> 17 déclarations.
4. **`compiler_exhaustifs_designation`** (A1 : non déductible ; maintenant que G-8 est corrigé, déduit) : **19** en `complet`, **16** en `attestees_seules`. Règles : `SPEC_CAMPAGNE_A.md` § 1.2
   (lignes `rd` et `rp` : chaque déclaration conforme compile un `exhaustif_designe_k(L, Cle, Source)` par source) et AFF-4 (« le manifeste compte les deux sources » d'une clôture par relation **et** postulat) :
   11 `rd` + 8 `rp` = 19 ; en `attestees_seules`, les 3 `rd` proposées sont des hypothèses, invisibles hors `complet` : 16. Le compteur du manifeste est ce champ. L'ancienne lecture (17 / 14, par couple langue-clé)
   est exclue par AFF-4. (Le constructeur produit 19 et 16 : l'attendu est écrit d'après le tableau de la spécification ; la concordance n'est pas un ajustement.)
5. **Vue croisée I/C** (`ksa_c_vue/3`) : inchangée pour `complet` et `attestees_seules` (elle ne comptait que les clôtures conformes) ; ajout de la vue `inv_x2` = celle de `complet`.
6. **Traces** : les anciens attendus restent dans `ksa_c_attendu_ancien/4` ; les deux clôtures non conformes dans `ksa_c_cloture_inv_x2/5`. Décision de l'orchestrateur (17/12) : cette adjudication
   change des attendus ; le jeu devient donc **KSA-2** (§ 3.3), KSA-1 restant identifiable (voir « De KSA-1 à KSA-2 »).

Règles citées : `spec_k_6_3`, `inv_x2`, `adjudication_17_12`, `aff4_deux_sources` (`ksa_regle/3`). Tests : `tests/plunit/test_campagne_a_couche_c.pl` (tests `neg_*` pour la configuration négative).

## Points d'attention

- Q-A2 : `cf3_03` est une **différence légitime (Q-A2 (a), 19/12)**, plus une question ouverte : (b2) est restreinte aux K sans alias non certain visible en
  `complet` ; INC-6 lit l'alias proposé en `complet`, d'où `etablie` en `attestees_seules`, attendu inchangé ;
  aucun attendu ne s'appuie sur (b2) ; `f3_06`, `f3_07` (texte avec négation) notent que (b2) ne s'y applique pas.
- Q-A3 : `cp_02` écrit le comportement constaté (réfutation identique au cas attesté) ; l'identification du postulat est dans `ksa_attend(q_a3, …)`.
- Q-A4 : les cas à postulat de clôture (`ca_03`, `f2_04`, `f7_01`, `cp_01`) et `f4_03` (postulat de `distincts` seul) ont des attendus d'exploitabilité par option.
- AFF-1 pour `f4_03` : la rédaction de B1 ne nomme pas le fait `distincts` (ambiguïté relevée par `test_tranche2_spec.pl`) ; l'attendu suit AFF-1 de la
  spécification de campagne, qui l'inclut.
- Les attendus des modes `attestees_seules` sont déduits de § 1.4 et § 6 (faits non certains invisibles, INV-K4 étendu) ; ils n'affirment pas (b2).
- Les noms, clés et individus de la couche C (`Pâris`, `lemme(N)`) : A6 choisit les deux lemmes de l'extrait de CI et change un NOM, jamais un attendu.
