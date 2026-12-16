# Mesure empirique de NOYAU 0.4, deuxième passe : commit 73f4d38 (06/12/2026)

Rôle : ingénieur Python (agent `python-engineer`, qualification empirique). Bancs de développement seulement : aucune référence
scellée, aucun jeu indépendant, aucun script de construction de référence n'a été ouvert. Rien n'a été commité. L'ancienne mesure
(`../mesure_noyau04_c0db07c/`) n'a pas été modifiée.

## 0. Synthèse

**Résultat.** Le point 13 (K restreint : `lexique_partiel/1`) corrige le défaut de sûreté de la mesure c0db07c. Aucune conclusion
inconditionnelle de la référence-fausse n'apparaît ; aucun statut ne change sans une règle du contrat ; le défaut d'outil 1 est corrigé.

Statuts de la condition suffisante (avant c0db07c → après 73f4d38) ; c1 et c2 sont **inchangés sur les 1494 paires**, le français aussi
(c3 et c4 : 751 `inconnue` des deux côtés, 0 changement) :

| config | langue | `etablie` | `etablie_sous_hypotheses` | `ecartee` | `inconnue` | `incomplet` |
|---|---|---|---|---|---|---|
| c1 (historique + d30) | en | 20 → 20 | 10 → 10 | 1 → 1 | 712 → 712 | 0 → 0 |
| c2 (historique) | en | 4 → 4 | 26 → 26 | 0 → 0 | 713 → 713 | 0 → 0 |
| c3 (vertical attestées) | en | **18 → 4** | **4 → 18** | **2 → 0** | 719 → 721 | 0 → 0 |
| c4 (vertical complet) | en | **18 → 4** | **4 → 18** | **2 → 0** | 719 → 721 | 0 → 0 |
| c1, c2 | fr | 0 → 0 | 21 → 21 | 0 → 0 | 730 → 730 | 0 → 0 |
| c3, c4 | fr | 0 → 0 | 0 → 0 | 0 → 0 | 751 → 751 | 0 → 0 |

Les 4 `etablie` qui restent en c3 et c4 sont dc-017 (base, #1, #2, #5), preuve `cle('COLOSSEUM')` (clé d'un nom propre, règle de 0.3,
tranche 2 non faite) ; aucun ne dépend de K.

Conclusions injustifiées (même définition qu'avant : « dit faux » = référence `ecartee` ou `ecartee_sous_hypotheses` ; « non
affirmée » = référence `inconnue` ou `non_certifiee`), nombres avant → après, toutes en anglais (fr : 0 sauf 4 conditionnelles non affirmées en c1 et c2, inchangées) :

| config | `etablie`, réf. dit faux | `etablie_sous_hypotheses`, réf. dit faux | `etablie`, réf. non établie sans signe négatif | `etablie_sous_hypotheses`, réf. `inconnue` ou `non_certifiee` |
|---|---|---|---|---|
| c1 | 2 → 2 (dc-017#2, sa-015#2) | 0 → 0 | 8 → 8 | 4 → 4 (fr) |
| c2 | 1 → 1 (dc-017#2) | 1 → 1 (sa-015#2) | 0 → 0 | 12 → 12 |
| c3 | 2 → **1** (dc-017#2) | 0 → **1** (sa-015#2) | 6 → **0** | 2 → **8** |
| c4 | 2 → **1** (dc-017#2) | 0 → **1** (sa-015#2) | 6 → **0** | 2 → **8** |

**Les paires qui changent (c3 et c4, identiques : 16 paires, toutes en anglais ; c1 et c2 : 0).**
- 14 `etablie` → `etablie_sous_hypotheses` : sa-015 (#2, #4, #5, base), rq-014 (#2, #3, #5, #6, base), ep-003#6, ep-016#6, co-020#2,
  mn-020#0, rq-010#1. Leur seule hypothèse est `inventaire_non_exhaustif` (`sens_inventorie(O, W)` sur chaque mot dont l'`etablie` ne
  reposait que sur le repli D20), dans les deux K. Règle : point 13 (« Le traitement » : en R1, le repli d'un mot sans `sens/4` d'un K
  `lexique_partiel(L)` ajoute `sens_inventorie(O, W)`).
- 2 `ecartee` → `inconnue` : ee-007#5 (« he does not weep »), ee-020#4 (« No feast is shown »). La référence dit `ecartee` pour les
  deux. L'`ecartee` de 0.4 c0db07c venait d'une négation touchant un mot du repli D20 réputé exhaustif ; le point 13 dit : « une négation
  qui le touche est au plus possible par lecture » (§ 3.3 : une négation possible ne réfute rien, G3). Le statut passe à `inconnue`
  (les atomes positifs ne sont plus tous établis), pas à `ecartee_sous_hypotheses`. **Perte de rappel (une `ecartee` vraie en moins),
  attendue et expliquée, gardée.**
- 4 paires gardent leur statut mais gagnent des hypothèses `inventaire_non_exhaustif` (même règle) : ep-018#2 et mn-006#2
  (`identite` → `identite + inventaire_non_exhaustif`), mn-023#1 et #2 (une ou plusieurs `sens_inventorie` de plus ; en c4, avec la
  connaissance non attestée du sens ouvert `dragon`, inchangée).

**Ce que deviennent les cas demandés.**
- **sa-015#2** (réf. `ecartee`) : `etablie` sans hypothèse → `etablie_sous_hypotheses` (sept `sens_inventorie`, dont `body`, `cross`, `nail`, `foot`,
  `lower`, `draw`, `of`), comme en c2. Ce n'est plus une conclusion inconditionnelle fausse ; c'est une conclusion conditionnelle que la
  référence dit fausse (1 en c2, c3, c4). Défaut de sûreté de c0db07c corrigé.
- **Les 6 autres `etablie` anglais** (ep-003#6, ep-016#6, rq-014 base, #3, #5, #6) : tous `etablie_sous_hypotheses` (`inventaire_non_exhaustif`) ;
  la référence les dit `non_certifiee` (ep) ou `inconnue` (rq). Aucun n'est plus inconditionnel : « `etablie` et référence non établie » : 6 → 0.
- **dc-017#2** : inchangé, `etablie` sans hypothèse dans les quatre configurations (c1 à c4), preuve `cle('COLOSSEUM')`, référence `ecartee`.
  Le point 13 ne la touche pas (tranche 2 non faite, E8). Reste la seule conclusion inconditionnelle que la référence dit fausse :
  attendue par le contrat (§ 8), donc pas une escalade nouvelle, mais elle reste ouverte (§ 7 ci-dessous).

**Omissions** (paires où la référence dit `etablie` et où le moteur ne conclut pas `etablie`) : fr inchangé (c1 à c4 : 261). En anglais,
c1 : 247 → 247 ; c2 : 254 → 254 ; **c3 et c4 : 247 → 254** (+7 : co-020#2, mn-020#0, rq-010#1, rq-014#2, sa-015#4, sa-015#5, sa-015#base). Ces
7 sont des conclusions **perdant leur inconditionnalité** (`etablie` → `etablie_sous_hypotheses`), pas des conclusions perdues ; l'outil les
compte comme omissions (statut ≠ `etablie`), comme pour c2 (254, même définition). Causes attribuées par l'outil (lecture littérale) : 3 fois
« connaissances » (mn-020#0, rq-010#1, rq-014#2), 4 fois « compilation » (compilation partielle : co-020#2, sa-015 #4, #5, base). Aucune de ces attributions
ne dit la vraie raison, l'hypothèse `inventaire_non_exhaustif` du point 13 : c'est un défaut de l'attribution, non du moteur (§ 6). Totaux
c3 et c4 en anglais (lecture littérale, avant → après) : 247 → 254 omissions : compilation 151 → 155 (les 4 pairs `partielle` ci-dessus), lexicalisation 50 → 50, connaissances 0 → 3
(les 3 pairs ci-dessus), représentation 11 → 10 et mixte 28 → 29 (mn-006#2, qui garde son statut mais gagne `sens_inventorie` : son attribution passe de « représentation » à « connaissances + représentation »,
même artefact), lecteur 4, non attribuée 3. Détail : `mesures.json`, `tableaux_noyau04.md`.
Les omissions des codes `etablie_sous_hypotheses` de la référence : inchangées partout.

**Aucun statut ne change sans règle du contrat. Pas d'escalade de changement inexpliqué.** Détail et listes complètes : `comparaison_c0db07c_73f4d38.md` / `.json`.

## 1. Ce qui est mesuré

Comme au § 1 de `../mesure_noyau04_c0db07c/LISEZMOI.md` : 216 cas, 1494 textes (751 fr, 743 en), une paire = un texte contre la condition suffisante
compilée de la définition de son cas ; référence de développement `reference_dev_v3_2.json` (recopiée, **identique octet pour octet** à celle de
l'ancien dossier, SHA-256 `6c7e243d…`) ; configurations c1 (historique, `--k-convention d30`), c2 (historique), c3 (`verticale_04_attestees`,
`--k-essai`), c4 (`verticale_04_complet`, `--k-essai`).

## 2. Différences de protocole avec c0db07c

1. **Code** : worktree détaché `/home/user/oedipamaas-qualif04b-wt` sur `73f4d38` + **la seule correction de l'outil** (`charger_cas`, fichier `outils/bancs/mesurer_moteur.py`
   appliqué en patch non commité ; branche de l'outil `claude/n04-qualif-outil` dans `/home/user/oedipamaas-n04-qualif-outil-wt`). `moteur_modifie_localement` : faux dans chaque `resultats_*.json`
   (il ne regarde que `oedipamaas/`) ; le moteur, l'oracle et le noyau sont ceux de 73f4d38.
2. **Cas** : `--dev /home/user/donnees/bancs_phase1/v3/cas` **directement** (plus de dossier de liens). `charger_cas` ignore `K.json` (un dictionnaire) et le dit sur stderr :
   `…/v3/cas/K.json ignoré : ce n'est pas une liste de cas (JSON de type dict)` (une ligne par lancement, `brut/journal_*.err`). `empreintes_des_cas` contient donc 10 fichiers (K.json en plus).
   Les 216 cas sont les mêmes (1494 paires par configuration ; mêmes clés de paires qu'en c0db07c, contrôlé par `comparer.py`).
3. **K verticaux reconstruits avec le point 13** (lecture seule) : `k.pl` attestées `bb614409…` (avant : `d2c5d5de…`), complet `e0a5a67d…` (avant : `fe8d768e…`). Le diff
   avec les versions `_avant_p13` est exactement `lexique_partiel_k(en)`, `lexique_partiel_k(fr)`, `perimetre_restreint_k(true)` et l'empreinte du fichier de rédaction : rien d'autre ne change dans K.
4. Le reste est identique (outil de mesure Prolog, adaptateur de scène, analyseurs, base, limites) ; `mesurer_moteur.py` : `e60f9697…` (avant `cf72f3e3…`, par la correction).

## 3. Les commandes exactes

```
export LANG=C.UTF-8 LC_ALL=C.UTF-8
git worktree add --detach /home/user/oedipamaas-qualif04b-wt 73f4d38 ; (cd … && git apply <correction de charger_cas>)
cp ../mesure_noyau04_c0db07c/reference_dev_v3_2.json .          # n'a pas été reconstruite
cd /home/user/oedipamaas-qualif04b-wt
python3 -B outils/bancs/mesurer_moteur.py --dev /home/user/donnees/bancs_phase1/v3/cas --reference <ce dossier>/reference_dev_v3_2.json \
    --sortie resultats_c1_historique_d30.json --tableaux tableaux_c1_historique_d30.md --k-convention d30
python3 -B outils/bancs/mesurer_moteur.py … --sortie resultats_c2_historique.json --tableaux tableaux_c2_historique.md
python3 -B outils/bancs/mesurer_moteur.py … --sortie resultats_c3_vertical_attestees.json --tableaux tableaux_c3_vertical_attestees.md \
    --k /home/user/donnees/k/verticale_04_attestees --k-essai
python3 -B outils/bancs/mesurer_moteur.py … --sortie resultats_c4_vertical_complet.json --tableaux tableaux_c4_vertical_complet.md \
    --k /home/user/donnees/k/verticale_04_complet --k-essai
# (scripts/lancer.sh NOM [options] ; scripts/lancer_tout.sh : c1 et c2 en parallèle, puis c3 et c4)

# l'appoint (mêmes K, mêmes limites) : scripts/lancer_complements.sh (les quatre en parallèle)
python3 -I scripts/entree_complement.py resultats_cN_….json entree_cN.json
swipl scripts/complement.pl /home/user/donnees/base entree_cN.json complement_cN_….json [--k-convention d30 | --k DOSSIER --k-essai]

python3 -I scripts/analyser.py .       # mesures.json, tableaux_noyau04.md
python3 -I scripts/tableaux.py .
python3 -I scripts/comparer.py ../mesure_noyau04_c0db07c .     # comparaison_c0db07c_73f4d38.{md,json}
```
`scripts/` : ceux de c0db07c (analyser, tableaux, complement.pl, entree_complement, fusionner_reference, inspecter) ; chemins mis à jour vers le nouveau worktree et le nouveau dossier
(`complement.pl`, `inspecter.pl`, `lancer*.sh`) ; **nouveaux** : `comparer.py`, `lancer_tout.sh`, `lancer_complements.sh` (le script d'appoint de c0db07c
enregistrait « code 0 » même si le swipl échouait ; le nouveau enregistre le code de swipl).
Limites : celles par défaut de l'outil (`OEDIPAMAAS_TEMPS` 120 s et `OEDIPAMAAS_INFERENCES` 10⁹ par paire, aucune variable posée), budget 300 000. **0 `incomplet`, 0 erreur de mesure** dans
les quatre configurations. Durées (machine partagée) : c1 627 s et c2 629 s (parallèles), c3 401 s et c4 398 s (parallèles) ; appoint 130 à 137 s (quatre en parallèle). Mesure complète (1494 paires), sans échantillon.
SWI-Prolog 11.0.0.

## 4. Contrôles

- **Appoint contre outil** : `controle_appoint_meme_statut` : 0 désaccord sur 1494 paires, dans les quatre configurations (`mesures.json`). Pas d'escalade de ce chef.
- **c3 = c4** sur les 1494 paires (même statut), comme en c0db07c.
- **Contrôle 0.3 (c1)** : 1473 / 1494 paires au statut de 0.3 ; les 21 autres sont les 21 paires françaises conditionnelles dues à la lecture inter-langue (inchangé).
- **Statuts de c1 et c2 : identiques, paire par paire, et `noyau` identique** (statut, hypothèses, qualification) : le K historique n'est pas touché par le point 13 (« vide pour l'adaptateur historique »).
- **Tests de l'outil** (`/home/user/oedipamaas-n04-qualif-outil-wt`) : `python3 -m pytest -q tests/test_mesure_bancs.py tests/test_outils_mesure_04.py` : 19 réussis ; les deux nouveaux tests de `charger_cas` échouent sur l'ancien code (contrôlé par retrait du correctif).

## 5. Empreintes

- Code : `73f4d38d14854106b24981c02ccf67c5cbf5d1d5` ; noyau 0.4 ; `mesurer_moteur.py` `e60f9697cdadd7b8f792e168256de48afa9dea91740d4aed766301caac286e02` ; `mesurer_moteur.pl` `78d61255…` ; `adaptateur_scene.pl` `0043d7c0…` ; `choix_k.pl` `49757bb7…` (comme en c0db07c).
- K vertical attestées : `k.pl` `bb61440950f052ea5a12f1a1352c026d09c910b1011030f19b133a39370424f5`, empreinte de K `65e8fe7d06bd040a60153fe16b1d8b9e98d588d0be8c969f941de89ceb438a95` (avant `d5081f90…`).
- K vertical complet : `k.pl` `e0a5a67d9caea518c78750a8723f2cd9ec6691256dff97638c39d4cf167bc41f`, empreinte de K `c76b2a829c2a2674490886427ce9e518a00644b7df794753c93a5203981106d5` (avant `e1a2616d…`).
- Référence : `reference_dev_v3_2.json` `6c7e243d4eafa7cefef38da593e2f5eb7740fe458cd2c67b8debbfc39521cb99`. Analyseurs de textes et de définitions, base : comme en c0db07c.
- Tous les fichiers de ce dossier : `SHA256SUMS.txt`.

## 6. Défauts et limites restants

1. **Attribution des omissions (§ 9) pour les paires devenues conditionnelles** : l'outil attribue une cause « compilation » ou « connaissances » aux 7 paires dont le seul écart avec la référence est
   la perte d'inconditionnalité par `inventaire_non_exhaustif`. La vraie raison est le point 13. Les tableaux d'omissions c3 et c4 mélangent donc « conclusion perdue » et « conclusion devenue conditionnelle » (la même définition qu'en c2). À corriger dans `analyser.py`, non fait ici (mesure, pas moteur).
2. **dc-017#2 reste `etablie` sans hypothèse (référence `ecartee`)** dans les quatre configurations : nom propre par clé, tranche 2 non faite. Hors point 13 ; la même escalade qu'en c0db07c.
3. **Perte de rappel d'`ecartee`** : ee-007#5, ee-020#4 (§ 0), expliquée par le point 13 / § 3.3.
4. **Sur ces K restreints, la condition suffisante n'établit plus rien sans hypothèse** hors dc-017 : tout le travail restant est conditionnel (`inventaire_non_exhaustif` sur chaque mot hors périmètre). C'est le comportement voulu par le point 13, et la raison pour laquelle ces K sont d'essai (`usage(tests)`).
5. **Défaut d'outil 1 de c0db07c** : corrigé (`charger_cas`). L'outil ne rend toujours pas la première preuve, les faits non certains par ressource, les occurrences et les éléments d'attribution : `complement.pl` et `analyser.py` en tiennent lieu (hors dépôt). `k_tout_certain` n'existe toujours pas.
6. **`empreintes_des_cas`** compte `K.json` (10 fichiers) : sans effet sur les statuts ; lisible comme dans les `brut/journal_*.err`.
7. Le reste des limites de c0db07c (§ 8 : « code » = paire, référence de développement à 61 éléments provisoires, « faux » = `ecartee`/`ecartee_sous_hypotheses`, K d'essai) vaut tel quel.

## 7. Escalades

Aucune de celles prévues : (a) pas de changement de statut inexpliqué ; (b) pas de nouvelle conclusion inconditionnelle que la référence dise fausse (dc-017#2 existait en c0db07c, tranche 2) ; (c) outil et appoint d'accord. À décider par l'orchestrateur : le sort de dc-017#2 (tranche 2) et si les omissions « devenues conditionnelles » doivent être comptées à part dans le § 9.

Résultats détaillés : `comparaison_c0db07c_73f4d38.md`, `mesures.json`, `tableaux_noyau04.md`, `tableaux_c*.md`, `resultats_c*.json`, `complement_c*.json`, `brut/`.
