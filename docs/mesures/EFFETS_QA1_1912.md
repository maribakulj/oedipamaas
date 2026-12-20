# Effets de Q-A1 (a) sur la couche C de la campagne A (mesure du 19/12)

Rôle : `researcher` (mesure). Brouillon : `etudes_1912/effets_qa1/ (archive donnees/banc-graphes)` (scripts, sorties, `SHA256SUMS`). Destination prévue : `docs/mesures/EFFETS_QA1_1912.md`.
Aucun fichier du dépôt ni du worktree `/home/user/wt-qa1` n'a été modifié ; aucun commit.
Source de la demande : `SPEC_QA1.md`, § 3 (revue ciblée des effets), et l'étude B5 / F2-L1 du 19/12 (`ETUDE_B5_F2L1.md`, critère C_E).

## Résumé

1. **Faits non certains émis.** AVANT (origin/main `ec1dec2b`) : 0. APRÈS (PR #65, `3a3672b`), `complet` : 4 alias (2 non attestés, 2 contestés) et 2 distincts (non attestés), soit 6 faits, 0 en `attestees_seules`. En `attestees_seules`, le K compilé est identique octet pour octet avant et après (`k.pl`, `violations.pl`).
2. **Conflits F-2 compilés.** 0 avant, 3 après en `complet` : 2 directs isolés (i03-i04, i05-i06), 1 sur chemin à 3 classes (i07-i08, prolongé par l'alias contesté i08-i09). Aucune violation de K (`violations.pl` inchangé) ; K chargeable.
3. **Mesure par requêtes.** 2 584 requêtes (graphes par paire de clés de noms d'individus, 5 formes, 4 combinaisons de langues). 2 516 (97,4 %) gardent le même statut ; **40 pertes** (1,5 %), **12 gains** (0,5 %), 16 latéraux. Les 68 différences viennent toutes des 5 paires de clés dont les individus sont liés par une relation non attestée (5 sur 157).
4. **Pertes.** Toutes sont des requêtes `distincts(x, y)` : 20 `etablie_sous_hypotheses` -> `non_certifiee` (INC-6, forme CF3-01) et 20 -> `inconnue` (la `distinction_supposee` disparaît). **0 perte `etablie`**, 0 perte D26 / `ecartee` : dans la couche C, chacun des 3 conflits a une extrémité sans clôture (CADOC, ERWAN, GONTRAN), donc aucune certification sans hypothèse n'existe avant. 32 pertes viennent d'un alias réfuté, 8 d'un alias contesté non réfuté (HILDEGARDE-IVON).
5. **Renforcements.** 12 gains par rapport à AVANT, dont **4 seulement plus forts que K⁻** (K sans ses alias réfutés) : GONTRAN-IVON, requête « même entité », limite B5 par chemin à nœud intermédiaire (i07 ~ i08 ~ i09, arête réfutée en tête, forme `l1_trois`), statut `etablie_sous_hypotheses`, **jamais `etablie`**. C_E marque ces 4 et aucune des 1 312 autres requêtes à preuve (0/1 312, Wilson [0 ; 0,3] ; 4/4, [51 ; 100], mais ces 4 sont une seule paire sous 4 combinaisons de langues). 0 déblocage d'INC-6, par structure (clôtures à un seul individu).
6. **Point d'attention.** Dans ces 4 preuves, l'alias non certain qui fonde le renforcement (i07-i08, i08-i09) **ne figure pas dans les hypothèses** (seules deux `designation_supposee` y sont). Le renforcement est donc invisible dans la qualification de la conclusion : c'est le cas que vise Q-A2.
7. **Complet / `attestees_seules`.** Avant : aucune différence sur les 2 584 requêtes. Après : 68 différences, toutes dues à Q-A1 (a). `attestees_seules` est inchangé.
8. **Pour la campagne B.** Les effets dépendent surtout des alias proposés ou contestés entre individus de clés voisines, même non réfutés (perte INC-6 sur `distincts`, gain sous hypothèse nommée sur `meme`). Les effets de la limite B5 et d'INC-6 par arête réfutée exigent des `distincts` certains, donc une relecture ; sans elle, ils sont absents du K de B. **Ces taux, tirés d'un K synthétique de 30 individus et de relations fixées à la main, n'ont aucune valeur de population.**

## 1. Méthode et commandes

**K compilés (4).** Même configuration, deux constructeurs : AVANT = `git archive origin/main` (`ec1dec2b`, contient #57, #60, #61, #62) ; APRÈS = worktree `/home/user/wt-qa1` (`3a3672b`, PR #65). Deux modes. Le constructeur d'origin/main et celui du worktree ne diffèrent, sous `oedipamaas/k/`, que par `compiler.pl`, `valider.pl` et le README (Q-A1 (a)) ; sous `oedipamaas/socle/`, que par `oedipamaas.pl` et `protocole.pl`, qui ne sont pas sur le chemin de `satisfaction.pl` et de `verificateur.pl`. Chaque K est chargé par le noyau de sa propre racine (le chargeur d'APRÈS refuserait le K d'AVANT : INC-C3 recalcule la vue avec son compilateur).
```
mkdir -p avant_src k && (cd /home/user/wt-qa1 && git archive origin/main) | tar -x -C avant_src
# pour R in avant_src (AVANT) et /home/user/wt-qa1 (APRÈS), pour C in synthetique_a synthetique_a_attestees :
(cd R && LANG=C.UTF-8 LC_ALL=C.UTF-8 swipl oedipamaas/k/construire.pl --config oedipamaas/k/configs/C.pl --sortie etudes_1912/effets_qa1/ (archive donnees/banc-graphes)k/{avant|apres}_C)
```
Les quatre constructions rendent le code 0.

**Requêtes.** La couche C n'a pas de cas de requête propre (`ksa_cas.pl`, section « couche C » : composition et vue seulement). Les cas ciblés CF3-01, CF-05, CF-06 sont de la couche I (K bâti par le harnais, pas par le constructeur) : ils ne dépendent pas de Q-A1 (a). La mesure construit donc, sans écrire de cas à attendu, **un graphe par paire de clés** (`mesure_requetes.pl`) :

| forme | graphe | requête | ce qu'elle exerce (cas de la couche I voisin) |
|---|---|---|---|
| a | une entité, un nom | `nom(x, [K1])` | contrôle |
| b | une entité, deux noms | `nom(x, [K1]) et nom(x, [K2])` | INC-5, limite B5 (F2-L1, `l1_trois`) |
| c | deux entités, `distinct(e1, e2)` | `nom(x, [K1]), nom(y, [K2]), distincts(x, y)` | INC-6 (CF3-01, `cf3_02`) |
| d | deux entités, sans `distinct` | même requête | `distinction_supposee` (CF-06, sans les deux clôtures) |
| e | deux entités, sans `distinct` | `... meme(x, y)` | D26 (CF-05, sans les deux clôtures) |

Clés : 10 clés d'individus touchés par une relation non attestée (ALDOVRAND, BERENGUER, CADOC, DAGOBERT, ERWAN, FAUSTINE, GONTRAN, HILDEGARDE, IVON, YSOLINE) et 8 témoins (JOVIN, KERLAN, LANDRY, MAELYS, NOLWENN, PARIS, GAUDRIC, EVRARD). Paires non ordonnées plus les auto-paires des 4 clés homonymes (157 paires) pour b à e, 18 requêtes de forme a. Langues (LT-LQ) : fr-fr, en-en, fr-en, en-fr. Total 4 x (18 + 4 x 157) = **2 584** requêtes par K. Clôtures : seulement celles de la couche C (une clé n'a une clôture que dans une langue ; sans clôture le noyau passe par `designation_supposee`).

**Exécution.** `satisfaction:satisfaire/5` (noyau et vérificateur du dépôt, sans modification). Pour chaque requête : statut, hypothèses, première preuve, C_E / C_X / C_C du prototype `critere_b5.pl` (copie de `architecte_b5/`, lecture), statut sous K⁻ (K APRÈS privé de ses alias réfutés, même version : module `kmoins` qui délègue à K) et verdict du vérificateur sur la preuve de K rejouée sous K⁻.
```
export LANG=C.UTF-8 LC_ALL=C.UTF-8
swipl -g main -t halt mesure_requetes.pl -- RACINE k/DOSSIER sorties/DOSSIER.tsv      # 4 fois, ~15 s chacune
swipl -g main -t halt agreger.pl > sorties/agregat.md                                  # tableaux T1 à T7
swipl -g main -t halt cas_illustratifs.pl -- /home/user/wt-qa1 k/apres_synthetique_a > sorties/cas_illustratifs.txt
```
Un second passage de `apres_synthetique_a` rend un TSV identique octet pour octet.

**Ordre des statuts** (comme la mesure du 17/12) : `etablie` > `etablie_sous_hypotheses` > autres. Un changement entre deux « autres » (`inconnue`, `non_certifiee`) est dit latéral. Décomposition de chaque différence : AVANT -> K⁻ (effet des relations non attestées **non réfutées** : alias contesté i08-i09, distincts proposés) puis K⁻ -> APRÈS (effet des **arêtes réfutées**).

## 2. Résultats

### 2.1 Faits non certains émis (T1)

| K | alias | attestés | non attestés | contestés | distincts | attestés | non attestés | compteurs du manifeste (alias / distincts non certains) |
|---|---|---|---|---|---|---|---|---|
| AVANT, `complet` | 8 | 8 | 0 | 0 | 6 | 6 | 0 | absents (compteurs créés par Q1-5) |
| APRÈS, `complet` | 12 | 8 | 2 | 2 | 8 | 6 | 2 | 4 / 2 |
| AVANT, `attestees_seules` | 8 | 8 | 0 | 0 | 6 | 6 | 0 | absents |
| APRÈS, `attestees_seules` | 8 | 8 | 0 | 0 | 6 | 6 | 0 | 0 / 0 |

Les comptes recalculés sur `k.pl` égalent ceux du manifeste et ceux de `ksa_cas.pl` (KSA-3 : 12, 8, 4, 2). Le compteur `compiler_relations_d_individus_non_attestees` vaut 6 dans les quatre K (inchangé). Les contestés sont 2 alias ; aucune distinction n'est contestée dans la configuration.

### 2.2 Conflits F-2 (T2)

| K | conflits F-2 | directs isolés | sur chemin |
|---|---|---|---|
| AVANT | 0 | 0 | 0 |
| APRÈS, `complet` | 3 : i03-i04, i05-i06, i07-i08 | 2 (i03-i04 proposé, i05-i06 proposé) | 1 (i07-i08 contesté ; la composante a 3 classes d'alias certains avec i08-i09) |
| APRÈS, `attestees_seules` | 0 | 0 | 0 |

« Direct isolé » : la composante d'alias quelconques de l'arête réfutée n'a que les deux classes de ses extrémités. « Sur chemin » : elle en a au moins trois. Les trois conflits sont ceux que la configuration déclare (`ksa_c_alias(..., conflit(...))`). L'ancien « zéro par structure » (G-1, G-7) devient 3 en `complet`, et reste 0 en `attestees_seules` par invisibilité, non par structure.

### 2.3 Statuts des requêtes, AVANT / APRÈS (T3, T3b, T5)

| forme | requêtes | inchangées | gains | pertes | latéraux | pertes depuis `etablie` | gains vers `etablie` |
|---|---|---|---|---|---|---|---|
| a | 72 | 72 | 0 | 0 | 0 | 0 | 0 |
| b | 628 | 620 | 8 | 0 | 0 | 0 | 0 |
| c | 628 | 608 | 0 | 20 | 0 | 0 | 0 |
| d | 628 | 608 | 0 | 20 | 0 | 0 | 0 |
| e | 628 | 608 | 4 | 0 | 16 | 0 | 0 |
| toutes | 2 584 | 2 516 | 12 | 40 | 16 | 0 | 0 |

Intervalles de Wilson 95 % (descriptifs, sans portée de population) : pertes 40/2 584 [1,1 ; 2,1] % ; gains 12/2 584 [0,3 ; 0,8] %.

Aucune requête de forme a (un nom) ne change. Les requêtes sur les clés témoins (certaines seules) ne changent pas. Les paires à `distincts` non attesté seul (ALDOVRAND-BERENGUER, YSOLINE-YSOLINE) : 16 requêtes chacune, **0 changement** : un `distincts` non certain ne contraint rien (c'est la mesure de `f4_07`, sans attendu écrit dans KSA-3).

Attribution (T3b, triplets AVANT / K⁻ / APRÈS) :

| effet | requêtes | cause |
|---|---|---|
| perte c : `etablie_sous_hypotheses` -> `non_certifiee` | 16 | arête réfutée (K⁻ garde `etablie_sous_hypotheses`) : excès de prudence d'INC-6, comme F3-P2 / `cf3_01` |
| perte d : `etablie_sous_hypotheses` -> `inconnue` | 16 | arête réfutée : l'hypothèse `distinction_supposee` n'est plus formable |
| perte c et d, HILDEGARDE-IVON | 4 + 4 | alias **contesté non réfuté** i08-i09 (K⁻ déjà à `non_certifiee` / `inconnue`) |
| gain b, e, HILDEGARDE-IVON | 4 + 4 | alias contesté, hypothèse **nommée** `connaissance_contestee(alias(i08, i09))` ; K⁻ identique |
| gain b, GONTRAN-IVON | 4 | **arête réfutée** : K plus fort que K⁻ (§ 2.4) |
| latéral e : `inconnue` -> `non_certifiee` | 16 | arête réfutée : le noyau signale une substitution candidate non certifiable |

`complet` contre `attestees_seules` (T5) : AVANT, 0 requête diffère (le mode ne change aucun statut ni aucune nature d'hypothèse sur ces requêtes) ; APRÈS, **68 requêtes diffèrent** (b 8, c 20, d 20, e 20), c'est-à-dire exactement les 40 pertes, 12 gains et 16 latéraux : `complet` est plus fort sur 12, plus faible sur 40, latéral sur 16. En `attestees_seules`, AVANT et APRÈS sont identiques sur les 2 584 requêtes.

### 2.4 Renforcements et critère C_E (T4)

Requêtes dont APRÈS a une preuve (`etablie` ou `etablie_sous_hypotheses`), contre le témoin K⁻ :

| statut APRÈS | plus fort que K⁻ | C_E depend | C_E independant | C_X depend | C_C contamine |
|---|---|---|---|---|---|
| `etablie` | non (158) | 0 | 158 | 0 | 0 |
| `etablie_sous_hypotheses` | oui (4) | 4 | 0 | 4 | 4 |
| `etablie_sous_hypotheses` | non (1 154) | 0 | 1 154 | 0 | 8 |

- **C_E** : 4/4 sur les renforcements, 0/1 312 ailleurs (Wilson [0 ; 0,3] %). Les 4 renforcements sont **une seule paire** (GONTRAN-IVON) vue sous 4 combinaisons de langues : l'échantillon indépendant est de 1. C_X (exact) et C_C (par composante) donnent aussi 4/4 ; C_C marque en plus 8 requêtes (HILDEGARDE-IVON, formes b et e), qui ne sont pas plus fortes que K⁻ : c'est la sur-approximation connue (`cc_sur_approx`).
- Le vérificateur, rejouant sous K⁻ la preuve de K, rejette ces 4 preuves (colonne `V` du TSV) ; il accepte toutes les autres preuves rejouées.
- **Hors du domaine défini de C_E.** L'étude définit C_E sur une preuve `etablie` (sans hypothèse). Ici les 4 preuves sont `etablie_sous_hypotheses` (la clé GONTRAN n'a pas de clôture : `designation_supposee`). C_E y est calculé comme critère de graphe (INC-5 et INC-6 sous K et sous K⁻) et concorde avec le statut sous K⁻ ; sa validité dans ce cas n'est pas couverte par les propositions P1 à P4 de l'étude.
- **0 renforcement `etablie`, 0 déblocage d'INC-6.** Structure de la couche C : les trois extrémités sans clôture (CADOC i03, ERWAN i05, GONTRAN i07) empêchent toute conclusion sans hypothèse qui passe par un conflit ; les clôtures sont à un seul individu pour les relations en jeu (les formes `inc6_*` de l'étude exigent des clôtures à plusieurs individus liés par un alias réfuté). Ces limites sont donc non observées ici, **non écartées**.

### 2.5 Cas illustratifs (`sorties/cas_illustratifs.txt`)

- **Limite B5 (b, GONTRAN-IVON, fr-fr).** AVANT : `non_certifiee`. APRÈS : `etablie_sous_hypotheses`, hypothèses `[designation_supposee(GONTRAN), designation_supposee(IVON)]`, C_E `depend`, témoin `inc5(e1, [i07], [i09])`. K⁻ : `non_certifiee`. La liaison i07 ~ i09 passe par i08 : i07-i08 est réfuté (distincts attesté i07/i08), i08-i09 est contesté. Les deux alias ne sont pas dans les hypothèses.
- **Alias contesté non réfuté (b et e, HILDEGARDE-IVON, en-en).** AVANT : `non_certifiee` (b), `inconnue` (e). APRÈS : `etablie_sous_hypotheses` avec l'hypothèse `connaissance_contestee(alias(i08, i09))` et ses jugements. K⁻ identique. C'est un gain honnête : la source incertaine est nommée.
- **Perte INC-6 (c, CADOC-DAGOBERT, fr-fr).** AVANT : `etablie_sous_hypotheses` (`designation_supposee(CADOC)`, distincts établi par le texte). APRÈS : `non_certifiee` (deux substitutions minimales). K⁻ : `etablie_sous_hypotheses`. Le même schéma vaut pour ERWAN-FAUSTINE, GONTRAN-HILDEGARDE, GONTRAN-IVON.
- **Distinction supposée perdue (d, CADOC-DAGOBERT).** AVANT : `etablie_sous_hypotheses` avec `distinction_supposee(x, y, [CADOC], [DAGOBERT])`. APRÈS : `inconnue` (partiel). K⁻ : comme AVANT.
- **Latéral (e, CADOC-DAGOBERT).** AVANT et K⁻ : `inconnue`. APRÈS : `non_certifiee` (deux substitutions `meme`).
- **Distincts non attesté seul (c, ALDOVRAND-BERENGUER).** Inchangé : `etablie_sous_hypotheses`, hypothèse `designation_supposee(BERENGUER)`, C_E `independant`.

## 3. Ce que cela implique pour le K de la campagne B

Inférence de structure à partir des mesures ci-dessus ; **non mesuré** : le dossier de la campagne B (48 clés, 174 individus candidats, archive `donnees/banc-graphes`) n'est pas dans ce poste, et K de B n'existe pas.

1. **L'effet principal ne passe pas par les conflits F-2.** Dans la couche C, 8 des 40 pertes et 8 des 12 gains viennent d'un alias contesté **non réfuté**. Pour B, tout alias proposé ou contesté entre individus que des noms (ou des clés voisines) rapprochent aura cet effet : perte INC-6 / `distinction_supposee` sur les requêtes `distincts`, gain sous hypothèse nommée sur `meme` et sur les noms multiples. C'est le comportement voulu de l'option (a), et il n'est borné que par le nombre de composantes d'alias non certaines.
2. **Les conflits F-2, la limite B5 et le déblocage d'INC-6 exigent des `distincts` certains.** Sans relecteur humain (décision du 17/12), K de B n'aura guère de `distincts` attestés entre individus d'une même clé : les arêtes réfutées seront rares ou nulles et C_E n'aura rien à marquer. Mesurer avant de tirer parti de cette absence : compter les arêtes réfutées, les composantes à au moins 3 classes avec une arête non certaine (candidates de la limite B5) et les clôtures de plus d'un individu liées par un alias non certain (candidates d'INC-6 débloquée).
3. **Le renforcement par chemin n'écrit pas l'alias dans les hypothèses** (§ 2.5). Si K de B contient de tels chemins, une conclusion pourra être plus forte sans que la relation incertaine figure dans sa qualification : à traiter avant l'usage d'entraînement (Q-A2). Les 4 cas mesurés sont seulement `etablie_sous_hypotheses`, mais le schéma, lui, ne dépend pas de la clôture.
4. **Taux de perte INC-6** (décision Q-P1 : attendre les fréquences réelles) : cette mesure donne le mécanisme et la taille de l'effet sur un K à relations fixées à la main (1,5 % des requêtes, 5 paires de clés sur 157), pas une fréquence réelle. Elle ne remplace pas la mesure sur K de B.
5. **Désignations non attestées (Q1-6)** : toujours non représentables (`individu/3` sans statut par nom). Si B en a besoin (noms proposés par une méthode automatique), le format de configuration doit être étendu avant la construction de K de B.
6. **À mesurer sur K de B** : (a) les compteurs `compiler_alias_non_certains` et `compiler_distincts_non_certains` ; (b) les arêtes réfutées, directs isolés / sur chemin ; (c) C_E, C_X sur toute preuve `etablie` et `etablie_sous_hypotheses` ; (d) statuts `complet` / `attestees_seules` sur un échantillon de requêtes réelles ; (e) pour les 5 formes ci-dessus, sur des paires de noms réellement co-présentes dans les descriptions.

## 4. Limites

- **K synthétique, aucune valeur de population.** 30 individus, 12 alias, 8 distinctions, 3 conflits, tous écrits à la main pour exercer la chaîne ; les 18 clés et les 5 formes de requêtes sont de mon choix, pas un échantillon. Tous les pourcentages (97,4 %, 1,5 %, 0,5 %) décrivent cette construction.
- **Requêtes non indépendantes.** 2 584 requêtes = 4 combinaisons de langues x (18 + 4 x 157) ; l'unité effective est la paire de clés (5 paires affectées sur 157), et les 4 renforcements sont 1 paire. Les intervalles de Wilson ne tiennent pas compte de cette dépendance.
- **Les cas de requêtes de la couche I (CF3-01, CF-05, CF-06) ne sont pas rejoués** : leur K n'est pas compilé. Les formes c, d, e en sont des analogues sans clôture des deux côtés ; les attendus `etablie` -> `non_certifiee` (CF3-01), `ecartee` -> `non_certifiee` (CF-05) et `etablie` -> `inconnue` (CF-06) n'ont pas d'équivalent mesuré ici. Une extension de la couche C avec des clôtures sur les deux extrémités d'un conflit demanderait de nouveaux individus : décision de l'orchestrateur, non faite.
- **C_E hors de son domaine** (§ 2.4) ; **un seul premier parcours** (F-26) : le statut rendu dépend de l'ordre de parcours des combinaisons, non vérifié ici.
- **Statuts ordonnés comme dans la mesure du 17/12** : `non_certifiee` et `inconnue` sont au même rang ; un passage de l'un à l'autre est dit latéral.
- **Noyau.** AVANT et APRÈS sont mesurés avec les `satisfaction.pl` et `verificateur.pl` de leur racine, identiques (diff de `oedipamaas/socle/` : seuls `oedipamaas.pl`, `protocole.pl`). K⁻ est reconstruit par un module délégant, pas par le constructeur.
- **Mesures défavorables gardées** : 40 pertes, 16 latéraux, renforcement invisible dans les hypothèses, C_E hors domaine, C_C sur-approximant (8 marqués à tort).

## 5. Fichiers (dans `etudes_1912/effets_qa1/ (archive donnees/banc-graphes)`)

- (le dossier `avant_src`, issu de `git archive`, a été supprimé après construction) ; `mesure_requetes.pl`, `agreger.pl`, `cas_illustratifs.pl`, `critere_b5.pl` (copie de l'étude B5, lecture) ;
- `k/` : les 4 K construits (`k.pl`, `manifeste.pl`, `violations.pl`, `jugements.pl`, `rapport.txt` ; intermédiaires supprimés) ;
- `sorties/` : 4 TSV (une ligne par requête : identifiant forme-LT-LQ-clés-groupe, statut, nombre et natures d'hypothèses, C_E, C_X, C_C, statut sous K⁻, verdict du vérificateur sous K⁻), `agregat.md` (T1 à T7), `cas_illustratifs.txt` ;
- `SHA256SUMS`.

## 6. Annexe : tableaux bruts (`sorties/agregat.md`)

### T1. Faits d'individus émis, par nature

| K | alias | dont attestés | dont non attestés | dont contestés | distincts | dont attestés | dont non attestés | dont contestés | manifeste : non certains (alias / distincts) |
|---|---|---|---|---|---|---|---|---|---|
| avant_synthetique_a | 8 | 8 | 0 | 0 | 6 | 6 | 0 | 0 | (absent) / (absent) |
| apres_synthetique_a | 12 | 8 | 2 | 2 | 8 | 6 | 2 | 0 | 4 / 2 |
| avant_synthetique_a_attestees | 8 | 8 | 0 | 0 | 6 | 6 | 0 | 0 | (absent) / (absent) |
| apres_synthetique_a_attestees | 8 | 8 | 0 | 0 | 6 | 6 | 0 | 0 | 0 / 0 |

- apres_synthetique_a : alias non certains 4, conflits F-2 (alias non certain à extrémités certainement distinctes) 3 : [i03-i04-direct_isole,i05-i06-direct_isole,i07-i08-sur_chemin(3)]
- apres_synthetique_a_attestees : alias non certains 0, conflits F-2 (alias non certain à extrémités certainement distinctes) 0 : []
- avant_synthetique_a : alias non certains 0, conflits F-2 (alias non certain à extrémités certainement distinctes) 0 : []

### T3. Statuts AVANT -> APRÈS, mode `complet`, par forme de requête

| forme | requêtes | inchangées | gains | pertes | latéraux | pertes `etablie` -> moins | gains -> `etablie` |
|---|---|---|---|---|---|---|---|
| a | 72 | 72 | 0 | 0 | 0 | 0 | 0 |
| b | 628 | 620 | 8 | 0 | 0 | 0 | 0 |
| c | 628 | 608 | 0 | 20 | 0 | 0 | 0 |
| d | 628 | 608 | 0 | 20 | 0 | 0 | 0 |
| e | 628 | 608 | 4 | 0 | 16 | 0 | 0 |
| tous | 2584 | 2516 | 12 | 40 | 16 | 0 | 0 |

### T3b. Triplets (AVANT, K⁻, APRÈS) en mode `complet`, hors triplets constants

| groupe | AVANT | K⁻ | APRÈS | requêtes |
|---|---|---|---|---|
| touche | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue | 16 |
| touche | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee | 16 |
| touche | etablie_sous_hypotheses | inconnue | inconnue | 4 |
| touche | etablie_sous_hypotheses | non_certifiee | non_certifiee | 4 |
| touche | inconnue | etablie_sous_hypotheses | etablie_sous_hypotheses | 4 |
| touche | inconnue | inconnue | non_certifiee | 16 |
| touche | non_certifiee | etablie_sous_hypotheses | etablie_sous_hypotheses | 4 |
| touche | non_certifiee | non_certifiee | etablie_sous_hypotheses | 4 |

(2516 requêtes sur 2584 ont le même statut AVANT, sous K⁻ et APRÈS.)

### T4. Critères du prototype sur les requêtes APRÈS à preuve (`etablie` ou `etablie_sous_hypotheses`), contre le témoin K⁻

| statut APRÈS | APRÈS plus fort que K⁻ | C_E depend | C_E independant | C_X depend | C_C contamine |
|---|---|---|---|---|---|
| etablie | plus_fort (0 requêtes) | 0 | 0 | 0 | 0 |
| etablie | non (158 requêtes) | 0 | 158 | 0 | 0 |
| etablie_sous_hypotheses | plus_fort (4 requêtes) | 4 | 0 | 4 | 4 |
| etablie_sous_hypotheses | non (1154 requêtes) | 0 | 1154 | 0 | 8 |

### T5. `complet` contre `attestees_seules`, par forme (requêtes dont les statuts diffèrent)

| forme | AVANT : diffèrent | APRÈS : diffèrent | dont complet plus fort | dont complet plus faible | dont latéral |
|---|---|---|---|---|---|
| a | 0 | 0 | 0 | 0 | 0 |
| b | 0 | 8 | 8 | 0 | 0 |
| c | 0 | 20 | 0 | 20 | 0 |
| d | 0 | 20 | 0 | 20 | 0 |
| e | 0 | 20 | 4 | 0 | 16 |
| tous | 0 | 68 | 12 | 40 | 16 |

### T5b. Mêmes statuts, natures d'hypothèses différentes entre `complet` et `attestees_seules`

AVANT : 0 requêtes ; APRÈS : 0 requêtes.

### T6. Requêtes qui changent de statut (langues fr-fr et en-en ; les couples fr-en / en-fr sont dans le TSV)

| forme | clés | langues | AVANT | K⁻ | APRÈS (hypothèses) | C_E | C_X | C_C | attestees_seules (AVANT = APRÈS) |
|---|---|---|---|---|---|---|---|---|---|
| b | [GONTRAN,IVON] | fr | non_certifiee | non_certifiee | etablie_sous_hypotheses [designation,designation] | depend | depend | contamine | non_certifiee |
| b | [HILDEGARDE,IVON] | fr | non_certifiee | etablie_sous_hypotheses | etablie_sous_hypotheses [connaissance_contestee] | independant | independant | contamine | non_certifiee |
| c | [CADOC,DAGOBERT] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [ERWAN,FAUSTINE] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [GONTRAN,HILDEGARDE] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [GONTRAN,IVON] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [HILDEGARDE,IVON] | fr | etablie_sous_hypotheses | non_certifiee | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| d | [CADOC,DAGOBERT] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [ERWAN,FAUSTINE] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [GONTRAN,HILDEGARDE] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [GONTRAN,IVON] | fr | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [HILDEGARDE,IVON] | fr | etablie_sous_hypotheses | inconnue | inconnue [] | - | - | - | etablie_sous_hypotheses |
| e | [CADOC,DAGOBERT] | fr | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [ERWAN,FAUSTINE] | fr | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [GONTRAN,HILDEGARDE] | fr | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [GONTRAN,IVON] | fr | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [HILDEGARDE,IVON] | fr | inconnue | etablie_sous_hypotheses | etablie_sous_hypotheses [connaissance_contestee] | independant | independant | contamine | inconnue |
| b | [GONTRAN,IVON] | en | non_certifiee | non_certifiee | etablie_sous_hypotheses [designation] | depend | depend | contamine | non_certifiee |
| b | [HILDEGARDE,IVON] | en | non_certifiee | etablie_sous_hypotheses | etablie_sous_hypotheses [connaissance_contestee] | independant | independant | contamine | non_certifiee |
| c | [CADOC,DAGOBERT] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [ERWAN,FAUSTINE] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [GONTRAN,HILDEGARDE] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [GONTRAN,IVON] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| c | [HILDEGARDE,IVON] | en | etablie_sous_hypotheses | non_certifiee | non_certifiee [] | - | - | - | etablie_sous_hypotheses |
| d | [CADOC,DAGOBERT] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [ERWAN,FAUSTINE] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [GONTRAN,HILDEGARDE] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [GONTRAN,IVON] | en | etablie_sous_hypotheses | etablie_sous_hypotheses | inconnue [] | - | - | - | etablie_sous_hypotheses |
| d | [HILDEGARDE,IVON] | en | etablie_sous_hypotheses | inconnue | inconnue [] | - | - | - | etablie_sous_hypotheses |
| e | [CADOC,DAGOBERT] | en | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [ERWAN,FAUSTINE] | en | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [GONTRAN,HILDEGARDE] | en | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [GONTRAN,IVON] | en | inconnue | inconnue | non_certifiee [] | - | - | - | inconnue |
| e | [HILDEGARDE,IVON] | en | inconnue | etablie_sous_hypotheses | etablie_sous_hypotheses [connaissance_contestee,designation,designation] | independant | independant | contamine | inconnue |

### T7. Requêtes par paire de clés : une ligne par paire dont au moins une requête change de statut, et les paires à distincts non attesté (langues égales, fr-fr / en-en)

| paire | requêtes (4 langues x 4 formes b-e) qui changent | forme(s) | gain | perte | latéral |
|---|---|---|---|---|---|
| [CADOC,DAGOBERT] | 12 | [c,d,e] | 0 | 8 | 4 |
| [ERWAN,FAUSTINE] | 12 | [c,d,e] | 0 | 8 | 4 |
| [GONTRAN,HILDEGARDE] | 12 | [c,d,e] | 0 | 8 | 4 |
| [GONTRAN,IVON] | 16 | [b,c,d,e] | 4 | 8 | 4 |
| [HILDEGARDE,IVON] | 16 | [b,c,d,e] | 8 | 8 | 0 |

- paire [ALDOVRAND,BERENGUER] (distincts non attesté) : 16 requêtes mesurées, 0 changent de statut.

- paire [YSOLINE,YSOLINE] (distincts non attesté) : 16 requêtes mesurées, 0 changent de statut.

