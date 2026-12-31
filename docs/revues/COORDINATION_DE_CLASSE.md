# Revues ciblées de la règle de renforcement « coordination_de_classe »

Deux revues ciblées (première sur v0.2, seconde sur v0.3), puis vérification des corrections v0.4 et v0.5 par rejeu des tests d'acceptation indépendants (26/12). Référence de revue du registre `renforcement.pl`.

## Vérification finale (v0.5, 26/12)

- N9 (genre à gabarit) : ligne hors domaine, inchangée (A11). A12 et A13 indépendants du rattachement UD (A15).
- Tests d'acceptation (`test_coord_classes_spec.pl`) contre la v0.5 avec l'entrée au registre : tous passent sauf `coord_11l61`, défaut de lecture antérieur (suffisante déjà insatisfaisable avant la règle, `meme` et `distincts` sur une même paire), gardé rouge et non affaibli.
- Invariants rejoués par l'implémentation et contrôlés par la revue : aucune ligne ne gagne `compilee` ; nécessaire inchangée ; inclusion 0 « non » ; typage K identique à l'octet ; les 60 lignes `compilee` notées sont dans le domaine prouvé.

Revue ciblée « coordination_de_classe » (F-28) — 25/12/2026 — commits revus 2780db1c, 517e7608, 1bd26d89 (depuis 7148226b ; tests indépendants 04bf4688) — spécification SPEC_COORD_CLASSES_v02.md, sha256 bcac2c1c47233887e81b9f6579f62f30a126815832eae2e1f7710bbed3f8cc25

### Revue ciblée de la règle de renforcement `coordination_de_classe` (D1, étape 0)

Rôle : auditeur sémantique. Lecture et exécution seulement : aucun fichier du dépôt, des worktrees ni des références n'a été modifié.
Toutes les exécutions ont eu lieu dans des clones de brouillon, sous `/tmp/revue_cc/brouillon/` :
- `impl` : la branche, plus les deux fichiers de la branche de tests ;
- `impl_reg` : la branche, avec une entrée d'essai au registre.

## 0. Verdicts

| Point | Verdict |
|---|---|
| Q1.a Coordination seule, chaque segment est un terme (les 60 `compilee`) | conforme |
| Q1.b Mélange coordination et juxtaposition (`H ∨ …`), segments rattachés sous un conjoint | **bloquant** pour l'inscription au registre (contre-exemple exécutable CE5, CE6) |
| Q1.c Genres | réserve : implication juste ; 48C30 à décider |
| Q1.d « que » dans « en tant que », « telles que », « pour que » | conforme (retrait seulement) |
| Q1.e Expression figée absente de la ressource (« flint and steel ») | à décider |
| Q1.f « et » sans `conj` ni `cc` (12A73 fr) | à décider (contre-exemple exécutable CE7) |
| Q1.g « à part » et marqueurs hors de la classe fermée | à décider |
| Q1.h Marques de fréquence et facultatif (§ 1 de la spécification) | non conforme (94L3331) ; sans risque de sûreté |
| Q1.i Lecture coréférente (« X and Y » d'un même référent, adjectifs coordonnés) | dépendance nommée, non tranchée |
| Q2 Invariants | conformes. Deux réserves mineures : défauts de lemme devenus bloquants ; note sur des lignes `non_prise_en_charge` |
| Q3 Les 15 tests historiques | changements admissibles d'après la spécification ; aucun ne révèle un défaut ; conditions en § 3 |
| Q3 Seconde passe C9 (144 lignes, 11P31521) | conforme : retrait sûr |
| Q4 Tests indépendants | conformes à la spécification. 30 échecs sur 371 : 1 rouge connu, 2 non-conformités de l'implémentation, 27 qui demandent une décision (§ 4) |

**Conclusion.** Le code ne fait que renforcer ou retirer. Tous les invariants mécaniques tiennent et sont rejoués. En revanche, la preuve n'est pas juste sur le domaine réel du code : elle définit la lecture conjonctive à partir de l'analyse UD, et non à partir du libellé. Il faut donc la corriger (C1, C5), avec une garde peu coûteuse, avant d'inscrire la règle au registre. Cette garde ne change aucune ligne de la base actuelle.

## 1. La preuve sur le domaine réel du code (Q1)

### Q1.a Coordination seule, chaque segment est un terme : conforme

Le contrôle a été refait avec le code de la branche, sur toutes les lignes `classe` et `genre` dont la partie propre contient « and », « et » ou « & ». Fichiers : `/tmp/revue_cc/brouillon/structure.pl` et `structure.tsv`, 2 113 lignes.

Les 60 lignes `compilee` renforcées ont toutes la forme `conjonction(Termes, [])`, avec un segment par terme : 59 paires et 23A3 fr, de trois termes. Dans ce cas, `Q_s = X₁ ∧ … ∧ Xₙ`, où chaque `Xᵢ` est la lecture d'un segment, la même que dans l'union. On a donc `Q_s ⊑ Φ_c` et `Q_s ⊑ Φ_u`. La seule hypothèse est l'hypothèse 1 de la preuve (la lecture d'un segment), que l'union partageait déjà.

Sur les 60 lignes relues, je n'ai trouvé aucune expression figée qui échappe à la ressource. « fox and hounds » (43C1112311) est sous « fox hunting ». « pestle and mortar » désigne deux objets.

### Q1.b Mélange coordination et juxtaposition, segments rattachés : bloquant (inscription)

**Le défaut.** La preuve (§ 2) pose `Φ_c = H ∨ (∃X₁ ∧ … ∧ ∃Xₙ)`, avec `H` et les `Xᵢ` tirés des chaînes `conj` de l'analyse. Or la lecture que la spécification prescrit vient du libellé : R1, « X, Y and Z exige X, Y et Z ».

Quand l'analyse UD ne met pas un conjoint dans la chaîne, deux cas se présentent :
- le segment devient une alternative à l'intérieur d'un terme, et l'on obtient `(X ∨ Y) ∧ Z` ;
- ou il devient juxtaposé, et l'on obtient `X ∨ (Y ∧ Z)`.

Aucune de ces deux formules n'implique `X ∧ Y ∧ Z`.

La preuve affirme que ses hypothèses « sont celles sous lesquelles l'union était déjà certifiée ». C'est faux pour l'hypothèse 2 : l'union ne dépend d'aucune analyse `conj`, puisque toute analyse donne la même union. Cette dépendance est propre à la règle.

**Contre-exemples exécutables.**
- Script : `/tmp/revue_cc/brouillon/ce/contre_exemples.pl`. Le lancer depuis `/tmp/revue_cc/brouillon/impl/tests/plunit` avec `swipl /tmp/revue_cc/brouillon/ce/contre_exemples.pl`.
- Montage : lecture synthétique de l'hôte 43C743, en et fr, à trois segments dans les deux langues. Le critère d3 de C1 reconnaît alors l'énumération.
- Registre : entrée d'essai.

| Cas | Analyse en | Statut | Q_s (en) | Image qui établit Q_s sans la lecture de R1 |
|---|---|---|---|---|
| CE5 | « horse, lion and eagle », `lion` en `appos` de `horse` | `compilee`, `[renforcee(coordination_de_classe)]` | `et([ou([horse, lion]), eagle])` | {lion, eagle} |
| CE6 | `horse` hors de la chaîne `lion`–`eagle` | `compilee`, `[renforcee(coordination_de_classe)]` | `ou([et([lion, eagle]), horse])` | {horse} |

Le français est bien analysé dans les deux cas : `et([cheval, lion, aigle])`, `compilee`, renforcée.

C9 ne rattrape pas CE5 : les deux langues ont la même signature (`et`/`et`, trois variables, aucune relation). Une ligne `compilee` peut donc porter la note tandis que sa suffisante n'implique pas la lecture admissible prescrite. Le plafond `etablissable` limite l'effet, mais la note affirme une preuve qui ne tient pas.

**Sur la base réelle.** 70 lignes sont `c(2, H non vide)` et 74 `c(2, sous-segment)`. Aucune n'est `compilee` : elles sont toutes `partielle`, le plus souvent par C1. Trois exemples réels :
- 11L5 fr, « le Droit Canon, l'éthique et les sciences théologiques » : `Q_s = DROIT CANON ∨ (éthique ∧ science théologique)`. Le droit canon seul suffit.
- 31A4 en : « diseases » est rattaché sous « disabilities ».
- 45A232 en : « Abundantia » est pris dans le terme de « peace ».

L'absence de ligne `compilee` tient aux données, pas à la règle.

**Corrections exigées.**
- **C1.** Une ligne dont l'analyse donne `Hors ≠ []`, ou un terme de plus d'un segment, ne garde pas `compilee`. Elle passe `partielle` avec une raison nommée (par exemple `coordination_incomplete`). C'est un retrait, conforme au principe « quand la portée est douteuse, le moteur s'abstient ». Effet sur la base du 25/12 : nul (0 ligne `compilee` concernée, `structure.tsv`).
- **C5.** La preuve est réécrite :
  - le domaine où la note est sûre est « chaque segment porte un conjoint » ;
  - l'hypothèse 2 est nommée comme propre à la règle ;
  - la phrase sur les hypothèses partagées avec l'union est corrigée.
- Un test d'acceptation, écrit par le testeur d'après C1, avec les montages CE5 et CE6.

### Q1.c Genres : réserve

L'implication tient. Chaque terme est une disjonction d'alternatives non vides de mots de genre, toutes présentes dans l'ancienne union ; les unités hors des termes restent des alternatives. Aucune ligne de genre n'est `compilee` : sur 74 lignes renforcées, toutes sont `partielle` ou `non_prise_en_charge`.

**À décider : 48C30**, « symbolic representations, allegories and emblems ~ applied arts ». Le groupe d'aspect `[apply, arts]` reste une alternative, « comme avant ». On obtient `Q_s = (A ∧ B ∧ C) ∨ genre(apply) ∨ genre(arts)` : le genre « arts » seul suffit, et la coordination n'est pas exigée. Le test indépendant échoue sur ce point. R1 (« autant de groupes exigés que de termes ») et § 1 (gabarit inchangé) se contredisent ici. Options :
- (a) conjoindre les aspects, ce qui sort du domaine et demande une v0.3 ;
- (b) garder l'implémentation, et le test exclut les genres à gabarit ;
- (c) abstention (`partielle`, raison nommée) pour un genre coordonné qui a des aspects.

Je recommande (c) : un retrait seulement.

### Q1.d « que » : conforme

L'abstention vaut aussi pour « en tant que » (12A44 fr, 92N1711 fr), « telles que » (46E81 fr), « pour que » (71G134 fr) et « autres que » (25GG22 fr). Ce ne sont que des retraits. La limite est écrite dans la preuve (§ 3).

### Q1.e « flint and steel » : à décider

L'entrée est absente de WordNet 3.0 (0 occurrence dans `wordnet.pl`) et de WOLF. 41B111 en reçoit `et([flint, steel])` ; il reste `partielle` par C1. Le français (« briquet ») est `invalide`.

L'exemple de la spécification contredit sa règle. R3 (c) dépend de la couverture de la ressource, et une liste ajoutée à la main serait une liste de mots pleins, interdite. Options :
- (a) accepter la limite écrite : la conjonction exige les deux mots, ce qui est plus fort que l'union, donc sûr ;
- (b) une ressource d'expressions figées revue à part, sous décision de la propriétaire.

### Q1.f « et » sans `conj` ni `cc` : à décider

CE7, dans le même script : l'anglais « horse and lion » est analysé sans `conj`, le français est bien analysé. L'anglais reste `compilee` en union (`ou([horse, lion])`), sans aucune raison. Le français est `compilee` renforcé.

C'est le cas réel de 12A73 :
- en : `et([marriage, divorce])`, renforcé ;
- fr : « et » analysé en `punct`, « divorce » en VERB, union gardée ;
- C9 ne voit rien : même signature au sommet (`et`, trois variables).

Sur la base, 137 lignes `partielle` et 18 `non_prise_en_charge` sont dans ce cas ; aucune n'est `compilee`. La lettre de R1 (la coordination est une chaîne UD) les met hors du domaine. Le principe de la consigne (« un et ne devient jamais une disjonction par défaut ») les y fait entrer. Options :
- (a) une raison d'abstention (par exemple `coordination_non_analysee`) quand un jeton « and », « et » ou « & » de la partie propre n'est le `cc` d'aucune chaîne qui couvre deux segments et que l'union a au moins deux alternatives ;
- (b) une limite écrite, avec un contrôle mécanique qui échoue si une telle ligne est `compilee`.

Je recommande (a) : un retrait seulement.

### Q1.g Marqueurs hors de la classe fermée : à décider

11G186 fr, « autres archanges à part Michel, Gabriel et Raphaël » : `Q_s` exige Gabriel et Raphaël, c'est-à-dire les exclus. La ligne est `partielle` (`metalangage`) ; l'anglais, avec « than », s'abstient.

CE4 (« eagle apart from horse and lion ») est renforcé et `partielle` par `non_lie`. L'implication de l'ancienne tient, mais la lecture d'exclusion n'est écartée que pour les sept marqueurs. Options :
- (a) étendre la classe fermée par une v0.3, avec des mots grammaticaux seulement : « à part », « apart from », « besides », « outre », « en dehors de », « sans »… ;
- (b) accepter la limite écrite.

### Q1.h Fréquence et facultatif (§ 1) : non conforme

94L3331, « Hercules in Hades, sometimes with Minerva and Mercury » :
- en : `Q_s` exige Hercule aux Enfers, Minerve et Mercure, malgré « sometimes » ;
- fr : `Hercule aux Enfers ∨ (Minerve ∧ Mercure)`.

La spécification exclut les marques de fréquence du domaine. 8 lignes renforcées portent une marque de la table fermée `necessaire_separee:frequence/2` ou du facultatif (`/tmp/revue_cc/brouillon/freq_touchees.tsv`) : 11P117 fr, 73A36 fr, 92L122 fr, 94L3331 en et fr, 91E73 en et fr, 73E3441 en. Aucune n'est `compilee`. Le risque de sûreté est nul : l'exigence est plus forte.

**Correction exigée (C2).** Aucun conjoint de la région d'une marque de fréquence ou du facultatif ne devient exigé. La région est celle que calcule déjà `necessaire_separee`. À défaut, abstention avec une raison nommée.

### Q1.i Lecture coréférente : dépendance nommée

« X and Y » d'un même référent (« king and priest »), ou des adjectifs coordonnés sur une même tête (32B382 en, « persons of European and Asiatic ancestry ») : `Q_s` renomme les variables, deux référents, et n'implique pas la lecture « un même x est X et Y ». Le § 3 de la spécification ne range pas cette lecture parmi les lectures admissibles ; l'union ne l'impliquait pas non plus. Aucune ligne `compilee` n'est concernée.

Le point tient à un principe non tranché : la liste des lectures admissibles d'un « et ». Je ne le tranche pas. Options :
- (a) l'exclure explicitement en v0.3 ;
- (b) l'admettre, ce qui exige que les termes soient des noms têtes de segments distincts pour garder `compilee` (C1 le donne en partie).

## 2. Les invariants (Q2), rejoués

Script de comparaison des deux index : `/tmp/revue_cc/brouillon/cmp.pl`, sur les 81 394 lignes de `base/requetes_index.pl` et `base_apres/requetes_index.pl`.

| Invariant | Résultat | Verdict |
|---|---|---|
| Reproductibilité | Clone `impl_reg` (entrée d'essai au registre), reconstruction complète (définitions 780 s, puis requêtes) : `definitions_index.pl` et `requetes_index.pl` **identiques à l'octet** à `base_apres` (`rejeu.out`) | conforme |
| Toute suffisante changée implique l'ancienne | 1 653 changées, toutes avec la note, 0 hors `classe` ou `genre`. Inclusion rejouée (K historique, d30, langue de la ligne) sur les 60 `compilee` et 200 lignes tirées (graine 20261299, 253 lignes distinctes) : **253/253 « oui »** (`incl_ech.pl`). L'implémenteur trouve 1 651 « oui » et 2 « indetermine » (12I213 en, 12I6 en : suffisante d'avant déjà insatisfaisable, signalée) | conforme |
| Nécessaire inchangée | 0 changement | conforme |
| Aucune ligne ne gagne `compilee` | 0. Transitions : 11P31521 en et fr seulement, `compilee` → `partielle` (`divergence_des_langues`) | conforme |
| Aucune raison retirée | 0. Ajoutées : `renforcee` 1 653, `divergence_des_langues` 144, `coordination_figee` 7, `coordination_sous_exception` 5, `portee_coordination_ambigue` 2 | conforme |
| Typage K identique | `typ_avant.norm` et `typ_apres.norm` identiques ; seules les empreintes de `version_typage` changent. Le test R7 indépendant (trois calculs) passe | conforme |
| R7 de F-28 (affichage) | `compiler_tout` affiche 32 en et 28 fr renforcées, par règle | conforme |
| Fichiers | 6 fichiers modifiés. Noyau, vérificateur, inclusion, codage, mondes, lecture des textes, `lire_libelles.pl`, `noms_propres.pl`, `libelles_iconclass.pl`, références et scripts interdits : intacts. `compiler_tout.pl` est hors de la liste, mais c'est la compilation des requêtes | conforme |
| Aucune liste de mots pleins | `marqueurs_d_exception/1` (classe fermée), lemmes de coordinateurs, étiquettes UPOS | conforme |

Familles : 1 289 changent, toutes sur des lignes renforcées. Les 60 `compilee` passent de `classe/2/[[type]]` à `classe/1/[[type]]`. Aucune famille n'est justifiée aujourd'hui (gel A8), et le plafond passe par la note. À retenir pour toute justification future par famille : une conjonction de deux référents entre dans la famille des classes à une tête.

Champ `Contraintes` : les définitions portent `coordination_de_classe(K, Union)`. Son seul consommateur moteur est `projection.pl`, qui ne lit que `assertions/1` et l'ignore. Voir Q4.

Réserves mineures :
- **C3.** Six atomes de type sont absents de la ressource parmi les 60 `compilee` : 25D13 fr `métau`, 25H19 fr `polder`, 31A55 en `undresse`, 31A55 fr `habillage` et `déshabillage`, 41A422 fr `draperie` (`lemmes.pl`). La conjonction rend ces suffisantes pratiquement insatisfaisables (le code est perdu). C'est sûr, mais le § 4 demande de le signaler comme défaut de lecture antérieur. À inscrire dans le rapport et la mesure.
- **C4.** La note `renforcee` est posée sur 4 lignes `non_prise_en_charge`. C'est sans effet, mais incohérent avec la branche d'abstention. Restreindre `appliquer_coordination(renforcee(_))` à `compilee` et `partielle`.

## 3. Les 15 tests historiques et la seconde passe C9 (Q3)

Aucun de ces tests ne doit être régénéré d'après la sortie. Le nouvel attendu s'écrit d'après R1 et R5, ou d'après F-28. Les conditions suivent.

| Test | Que dit l'attendu ancien | Verdict |
|---|---|---|
| `temoins:hearth_and_stove_union_41B2`, `monks_and_nuns_union_11P3152` | une tête seule établit le code : la convention d'union que Q-A ne retient pas comme lecture établie | changement admissible. Nouvel attendu (R1, R5) : une tête seule ne donne ni `etabli` ni `etablissable` ; les deux têtes donnent `etablissable` |
| `apres_revue_temoins:t_r4_…_41B2_en`, `…_41B2_fr`, `…_11P3152_en` ; `apres_revue:ce28_…_61E_fr`, `ce31_…_41C331_fr` | goldens dont la suffisante est l'union | changement admissible. Nouveau golden écrit à la main d'après R1 (la conjonction des lectures de segments du golden ancien), non copié de la sortie ; le golden ancien reste et l'on vérifie que le nouveau l'implique. Pour ce31, documenter l'asymétrie : en `coordination_figee`, fr conjonction |
| `invariant_des_corrections:a_24C216_en_…`, `c_73C9_en_…` | « les corrections C1 à C9 ne changent pas les requêtes », vérifié sur la requête finale | changement admissible par re-portée. Comparer à `version_union/3` (la compilation avant la coordination), pas à un golden régénéré |
| `test_analyse_corrigee_spec:propriete_compilee_ne_porte_que_des_notes` | ne connaît que `analyse_corrigee:note/1` | changement admissible d'après F-28 R1 (la note renforcée est une note) : employer `renforcement:note_de_compilation/1`, sans rien affaiblir d'autre |
| `test_renforcement:le_registre_est_vide_a_l_introduction`, `test_renforcement_base:part_renforcee_nulle_…`, `test_renforcement_limites_spec:…_registre_vide`, `test_renforcement_r3_final:registre_vide_et_aucune_renforcee_reussit` | état de l'introduction ; le commentaire dit qu'ils échoueront à dessein à la première inscription | à remplacer, à l'inscription seulement (donc après C1, C2, C5), par : le registre est exactement `coordination_de_classe`, la preuve existe, la revue cite ce document ; part renforcée non nulle affichée par langue et par règle |
| `test_d0b_genres:a4_codes_selon_le_mode` | sa non-vacuité reposait sur trois codes `conditionnel` de « Le Sacrifice d'Isaac » | pas un défaut, et ces trois codes étaient faux : 11I6111 « the three patriarchs together: Abraham, Isaac, Jacob », 71C25 « Isaac and Abimelech », 71C25212 « Isaac et Rébecca devant Abimélek ». Ce sont des codes faux évités, à compter au § 5. La propriété (le filtre par mode) ne change pas : le testeur ajoute un texte témoin dont le code ne dépend d'aucune coordination, en gardant les assertions de vide sur le texte actuel |

**Seconde passe C9 : retrait sûr.** `c8_c9/2` est monotone : elle ajoute des raisons et fait seulement passer de `compilee` à `partielle`. `ajouter_raisons_nouvelles/3` ne retire rien. Elle ne lève pas L11s : `corriger_voisinage/2` ne le fait jamais. F-28 R6 l'exige.

Sur les 144 lignes, une seule change de statut : 11P31521 en et fr. Là, la divergence est réelle : en « monk, friar » est une juxtaposition, donc une union (R4) ; fr « moines et frères » est une conjonction. Les 104 artefacts du critère (iii), le nombre de variables, touchent des lignes déjà `partielle` : sans effet de statut, à documenter. C9 ne se modifie pas dans cet incrément : ce serait une modification critique à part.

## 4. Les tests indépendants (Q4)

Conditions d'exécution :
- clone `impl` : les commits de la branche, plus `test_coord_classes_spec.pl` et `aide_coord_classes.pl` de 04bf4688 ;
- registre d'essai injecté par les tests ;
- `OEDIPAMAAS_BASE=/tmp/cc_impl/base` (la base d'avant) ;
- graine par défaut 25122601.

Résultat : **341 réussis, 30 échoués**, en 286 s (`/tmp/revue_cc/brouillon/spec_tests.log`).

| Échecs | Cause | Verdict |
|---|---|---|
| `coord_definition:coordination_conjonctive_un_groupe_exige_par_terme` (22 générateurs) ; `coord_metamorphique:definitions_…` (89 lignes `autre_champ_change`) | les groupes sont justes ; le champ `Contraintes` porte en plus `coordination_de_classe(K, Union)` | à décider. La spécification ne dit pas où vit l'accesseur de R7 ; le test demande plus qu'elle. Options : la v0.3 nomme ce marqueur et le test l'admet, lui seul ; ou l'accesseur recalcule l'union sans marqueur. Aucun risque de sûreté (Q2) |
| `hors_coordination_conjonctive_inchange` et `sans_coordination_…_ni_changement`, 94L3331 en et fr | fréquence | implémentation non conforme : C2 |
| `coord_requete:la_suffisante_exige_chaque_terme`, 48C30 en et fr | aspects en alternative | à décider (Q1.c) |
| `coord_11l61:defaut_anterieur_…` | défaut de lecture antérieur, gardé rouge à dessein ; la ligne est inchangée (le test R4 passe) | rouge connu, implémentation conforme |

Conformité des tests à la spécification : conformes. Les attendus viennent des libellés et de l'analyse UD. L'ancienne valeur vient du code d'avant, en sous-processus. Les tests vont aussi chercher les cas non tranchés au lieu de leur inventer un attendu. Rien n'indique un ajustement au code : l'implémentation n'a pas été lue, et la maquette n'a servi qu'à corriger les montages.

Lacunes à combler :
- aucun test sur le statut d'une ligne `H ≠ []` ou à sous-segment : à ajouter avec C1 ;
- aucun attendu après les étapes d'ensemble : C8 et C9 relèvent de la mesure, ce qui est déclaré ;
- l'entrée d'essai des tests pointe vers `docs/RENFORCEMENT_SUFFISANTE.md`. C'est sans effet pour l'essai, mais l'entrée de production devra pointer vers `docs/preuves/COORDINATION_DE_CLASSE.md`.

## 5. Corrections exigées et décisions

Avant l'inscription au registre :
- **C1** (bloquant) : la garde de Q1.b, avec son test ;
- **C5** : la preuve amendée ;
- **C2** : le domaine de fréquence et de facultatif ;
- **C3** : signaler les défauts de lemme devenus bloquants ;
- **C4** (mineur) : plus de note sur les lignes `non_prise_en_charge`.

Restent aussi les conditions de F-4 : la mesure du § 5 de la spécification (codes faux évités et justes perdus, fidélité à l'aveugle) n'est pas faite.

Décisions à formuler (orchestrateur ou propriétaire) :
- Q1.c, 48C30 ;
- Q1.e, la ressource des expressions figées ;
- Q1.f, « et » sans `conj` ;
- Q1.g, la classe fermée des marqueurs ;
- Q4, le marqueur dans `Contraintes`.

Dépendance nommée : Q1.i, les lectures admissibles d'un « et » coréférent.

Attribution des commits : le rapport de l'implémenteur (§ 8) signale un écart entre l'attribution des commits et l'environnement. À vérifier à la transcription avant la poussée.

Seconde revue ciblée « coordination_de_classe » (v0.3) — 26/12/2026 — commits revus 83d12a05, 7180dd17 (implémentation, au-dessus de 1bd26d89) ; tests a9707f44, dcf58f27 (au-dessus de 04bf4688) — AMENDEMENTS_v03.md, sha256 7d97a7e1c9de4f8e80c2577dfef15c05859cd212e6d8535332ab7d4bac5a8a96

### Seconde revue ciblée de la règle `coordination_de_classe` (amendements v0.3)

Rôle : auditeur sémantique. Je n'ai fait que lire et exécuter. Aucun fichier des worktrees, du dépôt ni des références n'a
été modifié.

Les exécutions ont eu lieu dans `/tmp/revue_cc/brouillon/v03/`, appelé `V` dans la suite :
- `V/fus` : clone de brouillon. Il contient 7180dd17, plus les cinq fichiers de tests de dcf58f27, réunis par un commit de
  fusion local ; les deux branches touchent des fichiers disjoints. S'y ajoute une entrée d'essai au registre, non
  commitée : `regle_de_renforcement(coordination_de_classe, 'docs/preuves/COORDINATION_DE_CLASSE.md', 'essai de revue v0.3 (brouillon)')`.
- `V/main` : clone de brouillon à 7148226b.

Les commits du rapport de tests (03d88084, 2c2bb80c) ont été réécrits par `filter-branch` en a9707f44 et dcf58f27. Leurs
arbres sont identiques (`git diff` vide).

## 0. Verdicts

| Point | Verdict |
|---|---|
| C1 / A1 (segment juxtaposé, sous-segment, terme sans lecture) | conforme |
| C2 / A3 (fréquence et facultatif) | conforme ; un cas limite à décider (§ 3.2, N12), non bloquant |
| C4 / A6 (aucune note sur `non_prise_en_charge` ni `invalide`) | conforme |
| C5 / A9 (preuve réécrite) | **non conforme sur un point** : genre dont des unités restent hors des termes (contre-exemple N9, § 3.1). Conforme ailleurs |
| A2 (« et » non analysé) | conforme |
| A4 (aspects d'un genre à gabarit) | **à décider** : l'implémentation et les tests ne lisent pas A4 de la même façon, et la lecture de l'implémentation ouvre N9 |
| A5 (« à part », « flint and steel ») | conforme |
| A7 (pas de marqueur dans `Contraintes`) | conforme |
| A8 (types absents) | conforme |
| CE1 à CE7 de la première revue | levés (CE4 : limite écrite, voulue par A5) |
| Q2.a ligne incomplète : note et suffisante renforcée gardées, statut `partielle` | conforme, sûr ; une réserve pour la mesure |
| Q2.b `91E73` fr, `(sanctuaire ∨ Deucalion) ∧ Pyrrha` | sûr. L'abstention sur toute la chaîne n'est pas requise. La place du segment retiré est à décider, non bloquante |
| Q2.c A2 sur les lignes déjà `partielle` | conforme ; les 11 lignes du testeur reçoivent la raison |
| Q2.d 41A5 en | `partielle`, `coordination_incomplete`, par `compiler/3` comme dans l'index |
| Q3 fusion, tests, suite complète | chaque échec est classé (§ 4) ; aucun défaut d'implémentation hors de N9 et de A4 |
| Q4 les 11 tests historiques réécrits | conformes à R1 ; ils ne sont pas ajustés au code (§ 5) |
| Verdict final | **pas encore** : une correction bloquante, peu coûteuse et sans effet sur la base (N9), plus la lecture de A4 à trancher (§ 6) |

## 1. Corrections exigées de la première revue (Q1)

### 1.1 Contre-exemples rejoués

Le script de la première revue a été rejoué sur `V/fus`, avec la base d'avant pour les lectures.
- Script : `V/ce/contre_exemples.pl`.
- Sortie : `V/ce/contre_exemples.log`.

| Cas | v0.2 | v0.3 |
|---|---|---|
| CE1, CE2 (sous-segment) | `partielle` par C1 | `partielle`, `coordination_incomplete` |
| CE3 (« and » sans `conj`) | union, sans raison | `partielle`, `coordination_non_analysee` |
| CE4 (« apart from ») | renforcé, `partielle` par `non_lie` | inchangé : limite écrite (A5 n'ajoute que « à part ») |
| CE5 (en : apposition) | **`compilee` renforcée, avec la note** | `partielle`, `coordination_incomplete`, aussi après C8 et C9 |
| CE6 (en : horse hors de la chaîne) | **`compilee` renforcée, avec la note** | `partielle`, `coordination_incomplete` (puis `divergence_des_langues`) |
| CE7 (en sans `conj`, fr bien analysé) | en union sans raison | `partielle`, `coordination_non_analysee` (puis `divergence_des_langues`) |

### 1.2 Amendements, vérifiés sur la base reconstruite

**Reproductibilité.** J'ai reconstruit la base depuis `V/fus` (entrée d'essai ; définitions puis requêtes, 1 590 s).
`definitions_index.pl` et `requetes_index.pl` sont **identiques à l'octet** à `/tmp/cc_impl/base_apres_v03`
(`V/rejeu.out`).

**Invariants**, rejoués sur les 81 394 lignes (`V/cmp.pl`, `V/cmp.out`) :

| Invariant | Résultat |
|---|---|
| Gain de `compilee` | 0 |
| Nécessaire changée | 0 |
| Type changé | 0 |
| Raison retirée | 0 |
| Suffisante changée | 1 643, toutes avec la note, aucune hors `classe` et `genre` |
| Transitions de statut | seulement `11P31521` en et fr, `compilee` → `partielle` (`divergence_des_langues`), comme en v0.2 |
| Raisons ajoutées | `coordination_incomplete` 205, `coordination_non_analysee` 17, `coordination_sous_exception` 6, `coordination_figee` 7, `portee_coordination_ambigue` 2, `divergence_des_langues` 144 |

**Inclusion.** Les 1 643 suffisantes changées ont été rejouées, avec le K historique, d30 et la langue de la ligne
(`V/incl_tout.pl`, `V/incl_tout.out`). Résultat : **1 641 « oui », 2 « indetermine »** (12I213 en, 12I6 en, connus :
suffisante d'avant déjà insatisfaisable), 0 « non ».

**R7, typage K.** J'ai recalculé le typage sur la base reconstruite (`outils/typage/calculer_typage.pl`, `V/typ.log`). Il
est identique à l'octet à celui d'avant (`/tmp/cc_impl/v02/typ_avant.norm`), hors les deux empreintes
`definitions_index` et `code`.

**R7 de F-28.** `compiler_tout` affiche 32 `compilee` renforcées en anglais et 28 en français, par règle
(`V/rejeu_req.log`).

**Domaine prouvé.** J'ai recalculé l'analyse de la coordination de la v0.3 sur les 24 290 lignes `classe` et `genre`
(`V/structure_v03.pl`, `.tsv`), puis je l'ai jointe à l'index (`V/joindre.pl`) :
- les 60 lignes `compilee` qui portent la note sont toutes des classes de forme `conjonction(Termes, [])`, avec un segment
  par terme et aucune raison : elles sont dans le domaine de la preuve ;
- aucune ligne de type compilé `classe` ou `genre` ne reste `compilee` avec une raison de la coordination.

**Par amendement :**

| Amendement | Constat |
|---|---|
| A1 | ventilation de l'implémenteur : 76 segments juxtaposés, 93 sous-segments, 3 lignes qui ont les deux, 33 termes sans lecture. 31A4 en, 11L5 fr et 45A232 en sont `partielle`, `coordination_incomplete` |
| A2 | 12A73 fr : `coordination_non_analysee` |
| A3 | 94L3331 en et fr : suffisante inchangée, sans note. 73A36 fr : Dieu le Père n'est pas exigé. L'interface `necessaire_separee:regions_facultatives/3` est en lecture seule ; les indices de la région sont ceux des mots de la phrase entière (`P-I`, P = 1), ce qui est cohérent avec `analyser_coordination/5` |
| A5 | « à part » fait s'abstenir sous deux analyses : `fixed`, et « part » tête de la locution (N4, N5 de `V/ce/ce_v03.pl`). « part » seul ne fait pas s'abstenir (N6). 11G186 fr : `coordination_sous_exception`. « flint and steel » est retiré de la preuve |
| A6 | 0 ligne `non_prise_en_charge` ou `invalide` porte une note ou une raison de la coordination |
| A7 | 0 occurrence de `coordination_de_classe(` dans `definitions_index.pl`. `exigences_en_union/4` recalcule l'union et lève une erreur sur une incohérence, sans repli |
| A8 | `v03/mesure/a8_types_absents.tsv` liste 182 lignes, dont les 5 `compilee` (31A55 en ; 25D13, 25H19, 31A55, 41A422 fr) |

### 1.3 La preuve réécrite (C5, A9)

Le texte est `docs/preuves/COORDINATION_DE_CLASSE.md`, au commit 7180dd17.

**Ce qui est corrigé :**
- la lecture conjonctive est définie par le libellé ;
- l'hypothèse 2 est nommée comme propre à la règle, et la phrase sur les hypothèses partagées avec l'union est corrigée ;
- chaque exclusion (A1 à A4, R3, R4) est nommée.

L'argument (1) est juste pour les classes. Sur une ligne `compilee` notée, `H` est vide, chaque terme est un segment
porteur d'un conjoint, chaque segment de `segments_de_base` est un terme (`termes_des_chaines/5` met tout autre segment en
`Sous` ou en `Hors`, donc A1), et chaque terme a une lecture. Donc `Q_s = Φ_c`. Les points (2), (3) et (4) sont justes en
tant qu'implications.

**Ce qui ne va pas (non conforme).** Le § 2 affirme : « La preuve du § 3 (1) vaut pour les lignes qui restent `compilee`
avec la note ». Le § 3 (4) dit qu'« un genre qui en a [des unités hors des termes] n'entre pas dans le domaine de (1) ».
Pourtant le tableau du § 2 ne donne aucune raison à A4. Le code ne retire pas `compilee` à un tel genre : voir N9, § 3.1.

**Précisions mineures à ajouter :**
- pour une classe, `Q_s = Φ_c ∧ G`, où `G` désigne les aspects du gabarit, conjoints avant comme après ;
- le golden ce28 fige la lecture incomplète de l'hypothèse 3 : « de villages » est lu sans « noms de ».

## 2. Lectures restées ouvertes (Q2)

### a. Ligne incomplète : note et suffisante renforcée gardées, statut `partielle`

**Conforme et sûr.**

Pour toute ligne de A1, `Φ_c ⊑ Q_s ⊑ Q_u`. En effet, `Q_s = H ∨ (T₁ ∧ … ∧ Tₙ)`, où chaque `Tᵢ` est la disjonction des
segments du terme, et la conjonction de tous les segments l'implique. C'est le schéma de F-28 R6 : une ligne attrapée par
une garde passe `partielle` et garde sa note. La preuve (§ 2) écrit que la note n'y vaut pas preuve. Au codage, une ligne
`partielle` donne au plus `candidat` (`codage.pl`).

**Réserve, pour la mesure F-4.** Quand UD rattache sous un conjoint un segment juxtaposé par « ; », la suffisante change
aussi la juxtaposition, que R4 voulait inchangée. Exemples :
- 41A5 en, « annexes and outbuildings; fencing; gate » donne `(annex ∨ fencing ∨ gate) ∧ outbuilding` : « fencing » seul
  ne suffit plus ;
- 31A4 en : « diseases » est rattaché sous « disabilities ».

Le seul effet est la perte de candidats que la lecture R1 + R4 justifie. La mesure du § 5 doit compter ces candidats
perdus sur les lignes A1.

L'autre lecture, revenir à l'union sur les lignes A1, est sûre aussi. Elle n'est pas exigée.

### b. `91E73` fr : `(sanctuaire ∨ Deucalion) ∧ Pyrrha`

**Sûr.** La ligne est `partielle`, avec `coordination_incomplete`. On a `Φ_c = Deucalion ∧ Pyrrha ⊑ Q_s ⊑ Q_u`, et
l'inclusion répond « oui ». Aucun conjoint de la région n'est exigé : C2 est respecté à la lettre.

**L'abstention sur toute la chaîne n'est pas requise.** Elle rendrait l'union, plus faible, contre le principe « un et ne
devient jamais une disjonction par défaut ».

**À décider, non bloquant : où mettre le segment retiré.** Il tombe sous le premier conjoint parce que UD rattache chaque
`conj` à la tête de la chaîne. La même forme le montre en synthétique : N1, « horse, lion and sometimes eagle », donne
`(horse ∨ eagle) ∧ lion`. L'anglais de 91E73, lui, le met en juxtaposition : `(Deucalion ∧ Pyrrha) ∨ shrine`.

Deux options :
- (i) garder l'implémentation ;
- (ii) traiter tout segment retiré par une région comme juxtaposé (`Hors`). On obtient `sanctuaire ∨ (Deucalion ∧ Pyrrha)`,
  la même forme dans les deux langues. Cette option respecte mieux la lettre de A3 (« leur coordination ne change pas » :
  le segment de la région garde son rôle d'alternative libre).

Je recommande (ii). Aucune ligne `compilee` n'est concernée.

### c. A2 sur les lignes déjà `partielle`

**Conforme.** A2 ne restreint pas le statut, et R3 ajoutait déjà ses raisons aux lignes `partielle`. Les 11 lignes du
testeur portent `coordination_non_analysee` dans l'index v0.3 : 11D3311 fr, 11I13 en, 11L31111, 11L31114, 11L31117 en,
12A73 fr, 45A232 en, 73D68 en et fr, 92C455 en, 92H1213 en.

Les « et » latins (« coeli et terrae », « sine Cerere et Baccho ») et « in and around » sont signalés. Ce n'est qu'un
retrait : aucune ligne ne change de statut par A2.

### d. 41A5 en

En v0.3, `compiler/3` donne `partielle` avec `[renforcee(coordination_de_classe), coordination_incomplete]`. L'index
donne en plus `divergence_des_langues` (`V/c41a5.pl`). Le cas d'abstention du testeur passe.

## 3. Contre-exemples nouveaux

Script : `V/ce/ce_v03.pl`. Sortie : `V/ce/ce_v03.log`. Les deux s'exécutent en UTF-8, depuis `V/fus/tests/plunit`.

### 3.1 N9 : genre à aspects, `compilee` avec la note, hors du domaine de (1) (non conforme)

**Montage.** Hôte 48C30 en, de type genre :
- partie propre « landscapes and seascapes » (chaîne `conj`, `cc` « and ») ;
- partie de gabarit « portraits ».

**Résultat :**

    type genre, statut compilee, raisons [renforcee(coordination_de_classe)]
    S = ou([et([genre(landscape), genre(seascape)]), genre(portrait)])

`genre(portrait)` seul établit la suffisante. Or `Q_s` n'implique pas `Φ_c` : la ligne est `compilee`, avec une note
dont la preuve ne couvre pas le cas. C'est contraire à F-28 Q1 (a). Le témoin sans aspect (N10) donne
`et([landscape, seascape])` : il est dans le domaine.

**Cause, dans le code.** `suffisante_de_genre/6` met en alternatives toutes les unités de genre du reste de la définition
(`Hs`) : aspects, mais aussi parenthèses (`exigences_de_parentheses`) et héritage. Aucune raison n'est posée quand
`Hs ≠ []`. Le cas des parenthèses est déduit de la lecture du code ; je ne l'ai pas exécuté.

**Gravité.**
- Effet sur la base : nul. Seules deux lignes de genre sont `compilee` (25H en et fr, sans coordination). Toutes les
  lignes de genre notées sont `partielle`, par C3.
- Pas de régression des codes : avant la règle, la même ligne était une union `compilee`.
- Mais c'est la même nature que CE5 et CE6 dans la première revue : la note affirme une preuve qui ne tient pas. C'est
  donc bloquant pour l'inscription.

**Correction.** C'est un retrait seulement. Quand `Hs ≠ []`, la ligne de genre passe `partielle` avec une raison nommée
(`coordination_incomplete`, ou une raison propre), ou bien elle n'est pas renforcée. La preuve est amendée en
conséquence : ligne A4 du tableau du § 2, et § 3 (4).

**Lien avec A4.** La lecture du testeur (« 48C30 reste inchangé » : un genre à gabarit n'est pas renforcé) couvre les
aspects, mais pas les parenthèses. La garde sur `Hs` reste nécessaire avec les deux lectures.

### 3.2 N12 : « horse and sometimes lion » reste une union `compilee` (à décider, non bloquant)

La région (R-b) va de « sometimes » à la fin. La chaîne réduite n'a plus qu'un membre, et le « and », hors de la région,
est couvert par la chaîne non réduite : A2 ne joue pas. Le résultat est `compilee`, `ou([horse, lion])`, sans raison de
coordination : « lion » seul établit la suffisante.

**Diagnostic.**
- Ce n'est pas une régression : main donnait la même union.
- C'est conforme à la lettre de A3 (« leur coordination ne change pas »).
- C'est contraire à la phrase de A2 : « un et ne reste jamais une union certifiée sans raison ».
- Le principe à appliquer n'est donc pas tranché par les amendements.

**Sur la base.** Cinq lignes ont une chaîne entièrement dissoute par une région, sans raison : 11P117 fr, 73A36 fr,
92L122 fr, 94L3331 en et fr. Toutes sont `partielle`. L'effet est nul.

**Options :**
- (a) une raison nommée, par exemple `coordination_incomplete`, quand une région dissout une chaîne conjonctive qui
  couvrait deux segments, alors que son coordinateur est hors de la région. C'est un retrait ;
- (b) une limite écrite dans la preuve, au § 5.

Je recommande (a).

### 3.3 Autres tentatives, sans défaut

| Cas | Résultat |
|---|---|
| N7, « horse or lion and eagle » (« or » hors `cc`) | conjonction des trois : plus forte que toutes les lectures, donc sûre |
| N8, premier « and » hors `cc` | conjonction des trois : sûre |
| N11, « horse and lion; eagle and dog » | conjonction des quatre : plus forte que la lecture R1 + R4 (`(h ∧ l) ∨ (e ∧ d)`), donc sûre. Des candidats sont perdus : à compter dans la mesure |
| N2, « sometimes horse and lion » (R-a, toute la proposition) | union inchangée, conformément à A3 |

## 4. Fusion d'essai et tests (Q3)

**Protocole.** Un processus par fichier, depuis `tests/plunit`, deux à la fois (`V/tests.sh`, repris de l'implémenteur).
- main 7148226b : base d'avant ; 152 fichiers ; `V/tests_main/`.
- `V/fus` : base reconstruite ; 153 fichiers ; `V/tests_fus/`.

Extraction des échecs par test : `V/echecs.sh`. Résultats : `V/echecs_main.tsv`, `V/echecs_fus.tsv`.

### 4.1 Tests d'acceptation (`test_coord_classes_spec.pl`)

Dans la suite complète, sans `OEDIPAMAAS_BASE_AVANT`, 8 tests échouent. Les échecs propres à ce mode (`coord_definition`
« un groupe par terme », `coord_forme`, `coord_reference`) viennent de l'environnement. Le test lit les définitions
« d'avant » dans la base courante, qui est reconstruite (« 1 == 2 » : le témoin des termes d'avant). C'est le contrat
écrit en tête du fichier.

Je les ai relancés avec `OEDIPAMAAS_BASE_AVANT=/tmp/cc_impl/base` (`V/accept/test_coord_classes_spec.log`, graine
25122601) : **442 réussis, 15 échecs**. Les groupes A1, A3, A5, A6, A7, R7, le plafond et le balayage passent tous.

| Échecs | Cause | Classe |
|---|---|---|
| `coord_11l61:defaut_anterieur_…` (1) | défaut de lecture antérieur, gardé rouge | rouge connu |
| `coord_definition:hors_coordination_conjonctive_inchange`, `coord_requete:sans_coordination_…`, `coord_gabarit_de_genre:le_genre_a_gabarit_est_inchange` : 48C30 et 48C90111, en et fr (12) | le test lit A4 « ligne entière inchangée » ; l'implémentation lit « aspects inchangés, termes conjoints » | **à décider** (lecture de A4). Voir N9 : la lecture de l'implémentation demande la garde de § 3.1 |
| `coord_non_analysee:et_sans_chaine_conj` (forme `punct_verbe` en), `…et_non_analyses_tires_au_hasard` (6 tirages, tous de cette forme en anglais) (2) | en anglais, une racine VERB fait du libellé synthétique une **scène** (type compilé `scene`, suffisante `horse ∧ evenement(lion)`), hors du domaine de § 1 (N13 de `V/ce/ce_v03.pl`). Le français reste `classe` et passe | **défaut du test** : le montage sort du domaine. À exclure en anglais, ou à remplacer par une forme qui reste une classe |

### 4.2 Les 11 tests historiques réécrits

Ils passent tous sur `V/fus` avec la base reconstruite :
- `test_compilation_fidelite` : `temoins` (les six témoins de 41B2 et de 11P3152), `apres_revue_temoins` (t9, t10, t11),
  `apres_revue` (ce28, ce31), `invariant_des_corrections` (p1, n2) et `golden_coordination` (2) ;
- `test_analyse_corrigee_spec` : `propriete_compilee_ne_porte_que_des_notes` ;
- `test_d0b_genres` : `a4_codes_selon_le_mode`.

Les échecs restants de ces trois fichiers sont exactement ceux de main (42, 3 et 1).

### 4.3 La suite complète, comparée à main

**Échecs nouveaux par rapport à main :**

| Test | Classe |
|---|---|
| `test_coord_classes_spec` (nouveau fichier) | voir § 4.1 |
| `test_renforcement:le_registre_est_vide_a_l_introduction`, `test_renforcement_base:part_renforcee_nulle_…`, `test_renforcement_limites_spec:…_registre_vide`, `test_renforcement_r3_final:registre_vide_et_aucune_renforcee_reussit` | **registre vide attendu** : ils échouent à dessein dès l'entrée d'essai ; à remplacer à l'inscription (`TESTS_CHANGES.md`) |
| `test_sujets_impl:separation:x0_la_commande_de_figure_est_intacte_dans_ce_depot` | **environnement** : l'entrée d'essai n'est pas commitée sous `oedipamaas/socle`. Sans elle (stash), le fichier passe, 260 sur 260 (`V/sujets_impl_sans_entree.log`) |
| `test_c24_parenthese_gabarit_spec:c24_bout_en_bout:individu_recit_bout_en_bout_graine_variable` | **environnement** (tirage à graine d'horloge). Le tirage a pris 11H(LEONARD) en (scène), ligne identique avant et après. La graine fixée échoue sur main pour 11H(LEONARD) fr : défaut antérieur, hors de la règle |

**Échec de main qui disparaît.** `test_usages_spec:omis_de_bout_en_bout:le_lot_omet_au_moins_un_code_de_chaque_classe_non_certifiee`
échouait sur main (« 0 > 0 » : un témoin de non-vacuité). La règle crée des codes plafonnés, ce qui donne au témoin de
quoi compter. Rien n'est à corriger.

**Échecs communs à main et à `V/fus`, identiques test par test** (122 entrées, 16 fichiers) : `test_analyse_corrigee_spec`
(3), `test_c24_parenthese_gabarit_spec` (6), `test_compilation_fidelite` (42), `test_d0b_genres` (1), `test_d_r_recit`,
`test_defauts_ressource`, `test_inv_nec_base` (2), `test_lot1_*`, `test_lot2_*`, `test_lot3_*`, `test_necessaire_separee`
(6). Ils sont **antérieurs à la modification**, sur la même base de développement. `test_k_verticale` vient de
l'**environnement** : le K `verticale_04_attestees` est absent de `/home/user/donnees/k/`.

**Aucun échec n'est un défaut de l'implémentation**, en dehors de la lecture de A4. N9 n'est exercé par aucun test.

## 5. Les 11 tests historiques suivent-ils R1 (Q4) ?

Oui. Ils ne sont pas ajustés au code.

| Test | Constat |
|---|---|
| Goldens ce28, ce31, t9, t10, t11, p1, n2 | chaque nouveau golden est **la conjonction, dans l'ordre, des disjoints du golden ancien**. C'est une transformation mécanique de R1 sur la référence ancienne, non une copie de la sortie. Les anciens goldens restent. `golden_coordination` vérifie que le nouveau implique l'ancien, et que l'inverse est faux |
| Aplatissement de `et` | associativité : sans effet sémantique |
| Note tolérée sur une ligne `partielle` (p1) | plus faible que l'invariant « toute suffisante changée porte la note », qui est contrôlé ailleurs (`V/cmp.out` : 0 suffisante changée sans note) |
| Témoins `temoins:*` | une tête seule n'établit pas ; les deux têtes donnent exactement `etablissable` (R5, F-28 R4) |
| `propriete_compilee_ne_porte_que_des_notes` | admet `renforcement:note_de_compilation/1`, et la seule règle `coordination_de_classe` (F-28 R1) |
| `a4_codes_selon_le_mode` | le témoin « Isaac et Rébecca devant Abimélek » est le libellé français de 71C25212. L'attendu (des codes) vient de R1 : le texte satisfait la conjonction. L'assertion ajoutée, « d1, d3, d5, d6 ne reçoivent ni 11I6111, ni 71C25, ni 71C25212 », vient aussi de R1 |

Remarques sans conséquence :
- `a4_codes_selon_le_mode` : ma première revue demandait un témoin indépendant de toute coordination. Le témoin retenu
  dépend de la règle, donc il devra changer avec elle. C'est admissible.
- `invariant_des_corrections` (p1, n2) compare la requête finale à un golden réécrit à la main, au lieu de
  `version_union/3`. C'est admissible : le golden ancien est gardé, et l'implication est vérifiée.
- Dans `coord_balayage`, le seuil de non-vacuité est passé de 20 à 8 d'après le compte des données (12 lignes). Il ne
  dépend pas de l'implémentation : le critère ne lit que les définitions d'avant et l'analyse UD.

## 6. Verdict final

**La règle ne peut pas encore être inscrite au registre.** Il faut d'abord :
1. **N9 (bloquant, peu coûteux, effet nul sur la base).** Une ligne de genre dont des unités restent en alternative hors
   des termes (aspects, parenthèses, héritage) ne garde pas `compilee` avec la note : `partielle` avec une raison nommée,
   ou pas de renforcement. Il faut aussi la phrase correspondante dans la preuve (§ 2, ligne A4, et § 3 (4)), et un test
   écrit par le testeur avec le montage N9.
2. **Trancher la lecture de A4** (orchestrateur). Deux options :
   - « ligne entière inchangée », la lecture du testeur ;
   - « aspects inchangés, termes conjoints », la lecture de l'implémentation, avec la garde de 1.

   Les 12 échecs se règlent selon ce choix, côté code ou côté test.
3. **Corriger le montage A2 `punct_verbe` en anglais** (défaut du test).

Sont non bloquants, à décider ou à écrire comme limites :
- la place d'un segment retiré par une région (Q2.b, option ii recommandée) ;
- N12 (option a recommandée) ;
- les candidats perdus sur les lignes A1, à compter dans la mesure.

Une fois 1 à 3 faits, je ne vois **pas d'autre obstacle que les réserves de mesure de F-4** :
- codes faux évités et justes perdus, par langue et par case de preuve, sur des textes qui n'ont pas servi au diagnostic ;
- fidélité à l'aveugle sur 100 lignes par langue (graine 20261226).

Comme la correction 1 touche le noyau de la règle, elle demande une vérification ciblée, mais pas une nouvelle revue
complète. Il suffit de rejouer N9, `V/joindre.pl` et l'inclusion.

## Résumé

- Les corrections de la première revue sont levées : C1, C2, C4, C5 (sauf un point), A1 à A8, et CE1 à CE7.
- La base se reconstruit à l'octet. Les invariants, l'inclusion (1 641 « oui », 2 « indetermine » connus) et le typage K
  sont rejoués et tiennent. Les 60 lignes `compilee` notées sont toutes dans le domaine prouvé.
- **Un nouveau contre-exemple exécutable, N9** : un genre à aspects reste `compilee` avec la note, alors que
  `genre(portrait)` seul établit la suffisante. C'est bloquant pour l'inscription, avec un effet nul sur la base et une
  correction par simple retrait.
- La lecture de A4 est à trancher : elle explique 12 des 15 échecs d'acceptation. 2 viennent d'un défaut du test (montage
  anglais devenu scène) ; le dernier est le rouge connu 11L61.
- Dans la suite complète, les échecs nouveaux par rapport à main sont : le registre vide attendu (4), l'environnement (2)
  et le fichier d'acceptation. Les autres échecs sont identiques à main.
- Les 11 tests historiques suivent R1 et passent.
- Sont non bloquants, à décider : la place du segment retiré par une région (91E73 fr) et N12 (« X and sometimes Y »
  reste une union).
