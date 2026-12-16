# Mesure empirique de NOYAU 0.4 : code d'intégration final, commit 6f09031 (07 et 08/12/2026)

Rôle : ingénieur Python (agent `python-engineer`, mesure). Même protocole que `../mesure_noyau04_3eccd53/` (mêmes 216 cas, 1494 textes, mêmes configurations c1 à c5,
mêmes options, même référence de développement `reference_dev_v3_2.json`, SHA-256 `6c7e243d…`, identique) ; seuls les chemins du code changent (`/home/user/oedipamaas-n04-wt`, commit **6f09031**,
arbre non modifié). Aucune référence scellée, aucun jeu indépendant, aucun script de construction de référence n'ont été ouverts ; rien n'a été commité ni modifié (dépôt, bancs, références,
oracle, K). Les mesures anciennes (`../mesure_noyau04_3eccd53/`, `73f4d38`, `c0db07c`) sont intactes. Le français et l'anglais sont séparés partout.

## 0. Synthèse

**Aucune conclusion `etablie` nouvelle, aucune escalade pour ce motif.** Les `etablie` sont un sous-ensemble strict de ceux de 3eccd53 (c1 : 19 en anglais ; c2 à c5 : 4, tous dc-017 ; 0 en français).
**Exactement 3 paires changent, toutes vers `inconnue`**, et les mêmes dans toutes les configurations où elles étaient conclues : co-022#0 (en), sa-015#2 (en), mn-012#3 (fr). Cause vérifiée : le fait de
modalité de la phrase passe de `affirme` à `anterieur` (11 éléments touchés, dont ces 3 ; § 2). **Écart à l'attendu, à lire :** co-022#0 et sa-015#2 changent aussi dans **c1** (attendu : c2 à c5), et mn-012#3 ne change pas
dans c3 et c4 (déjà `inconnue`) : mêmes paires, même cause, rien d'autre. **Le K Iconclass de cette mesure n'est pas celui de 3eccd53** (§ 6, point d'attention).

Statuts de la condition suffisante, 1494 paires (751 fr, 743 en ; 0 `incomplet`, 0 erreur de mesure ; appoint et outil d'accord sur 1494/1494 paires par configuration). Entre parenthèses : 3eccd53 quand différent.

| config | langue | `etablie` | `etablie_sous_hypotheses` | `ecartee` | `inconnue` |
|---|---|---|---|---|---|
| c1 (historique + d30) | fr | 0 | 20 (21) | 0 | 731 (730) |
| c1 | en | 19 (20) | 10 (11) | 1 | 713 (711) |
| c2 (historique) | fr | 0 | 20 (21) | 0 | 731 (730) |
| c2 | en | 4 | 25 (27) | 0 | 714 (712) |
| c3 (verticale attestées) | fr | 0 | 0 | 0 | 751 |
| c3 | en | 4 | 17 (19) | 0 | 722 (720) |
| c4 (verticale complet) | fr | 0 | 0 | 0 | 751 |
| c4 | en | 4 | 17 (19) | 0 | 722 (720) |
| **c5 (Iconclass)** | **fr** | 0 | **18 (19)** | 0 | 733 (732) |
| **c5 (Iconclass)** | **en** | 4 | **25 (27)** | 0 | 714 (712) |

Conclusions injustifiées (définitions de 3eccd53 : « dit faux » = référence `ecartee` ou `ecartee_sous_hypotheses` ; « non affirmée » = `inconnue` ou `non_certifiee`), fr / en :

| config | `etablie`, réf. dit faux | `etablie_sous_hypotheses`, réf. dit faux | `etablie`, réf. non établie sans signe négatif | `etablie_sous_hypotheses`, réf. non affirmée |
|---|---|---|---|---|
| c1 | 0 / 1 (dc-017#2) (avant 0 / 2) | 0 / 0 (avant 0 / 1) | 0 / 8 | 3 / 0 (avant 4 / 0) |
| c2 | 0 / 1 (dc-017#2) | 0 / 0 (avant 0 / 2) | 0 / 0 | 3 / 8 (avant 4 / 8) |
| c3, c4 | 0 / 1 (dc-017#2) | 0 / 0 (avant 0 / 2) | 0 / 0 | 0 / 8 |
| **c5** | 0 / 1 (dc-017#2) | 0 / 0 (avant 0 / 2) | 0 / 0 | **3 / 8** (avant 4 / 8) |

Omissions (réf. `etablie`, moteur non `etablie` ; les paires **devenues conditionnelles** sont comptées à part), fr / en : inchangées par rapport à 3eccd53 dans les cinq configurations (aucune des 3 paires qui changent n'a la référence `etablie`).

| config | réf. `etablie` | ancienne définition | dont devenues conditionnelles | **omissions proprement dites** |
|---|---|---|---|---|
| c1 | 261 / 257 | 261 / 247 | 13 / 9 | 248 / 238 |
| c2 | 261 / 257 | 261 / 254 | 13 / 16 | 248 / 238 |
| c3 et c4 | 261 / 257 | 261 / 254 | 0 / 9 | 261 / 245 |
| **c5** | 261 / 257 | 261 / 254 | 11 / 16 | 250 / 238 |

Causes d'omission (attribution littérale d'`analyser.py`) : identiques à 3eccd53 (`synthese_tableaux.md`). Codes `etablie_sous_hypotheses` de la référence omis : 148 / 152 (c1, c2, c5), 149 / 152 (c3, c4), inchangés.
Codes conclus par paire, c5 : fr 18 (tous conditionnels), en 29 (4 inconditionnels, 25 conditionnels).

**Évolution 3eccd53 → 6f09031 par paire** (détail § 2) : c1 3 paires (fr 1, en 2), c2 3 (1, 2), c3 2 (0, 2), c4 2 (0, 2), c5 3 (1, 2). Effet K Iconclass (c4 → c5) : 26 paires (fr 18, en 8) passent de `inconnue` à `etablie_sous_hypotheses` (27 avant : mn-012#3 en moins), aucune ne change dans l'autre sens.
**Sélectivité c5** (§ 3) : inchangée (257,1 codes conclus par texte positif en fr ; 69,6 en en ; 8 textes fr interrompus à 300 s comme avant). **Temps** (§ 4) : chargement du K Iconclass 101 s (mur) au lieu d'environ 38 min ; mesure c5 177 s (avant 2 686 s) ; passe de sélectivité c5 91 min (avant 131 min).

## 1. Ce qui est mesuré et comment

Commandes (scripts dans `scripts/`, ceux de 3eccd53 avec les chemins adaptés ; `chaine_complete.sh` les enchaîne, un seul processus lourd à la fois ; `LANG=C.UTF-8 LC_ALL=C.UTF-8`, `ulimit -v` 7 Go pour c1 à c4 et leurs appoints, 9 Go pour c5, `--stack-limit=3g` pour c5 et la sélectivité) :
```
scripts/lancer.sh c1_historique_d30 7 --k-convention d30 ; scripts/chaine_petits_k.sh           # c1 appoint ; c2, c3, c4 : mesure puis appoint (c3, c4 avec --k-essai)
PILE3G=1 scripts/lancer.sh c5_iconclass 9 --k /home/user/donnees/k/iconclass_04               # sans --k-essai : usage(normal), comme en 3eccd53
PILE3G=1 scripts/lancer_complement.sh c5_iconclass 9 --k /home/user/donnees/k/iconclass_04
scripts/lancer_codage.sh c4_vertical_complet_pas1 7 1 --k …/verticale_04_complet --k-essai ; scripts/lancer_codage.sh c2_historique_pas1 7 1 ; scripts/lancer_codage.sh c5_iconclass_pas1 9 1 --k …/iconclass_04
python3 -I scripts/analyser.py . ; scripts/tableaux.py . ; scripts/comparer.py ../mesure_noyau04_3eccd53 . ; scripts/injustifiees_c5.py . c5 20261207 20
python3 -I scripts/selectivite.py . c2_pas1=… c4_pas1=… c5_pas1=… ; scripts/comparer_selectivite.py . ../mesure_noyau04_3eccd53 ; scripts/synthese.py . ../mesure_noyau04_3eccd53
scripts/chargement_k.pl  (chargement seul du K : valider_et_choisir_k puis k_module)
```
Base : `reconstruire_chaine.pl --controle` dit « chaîne à jour » (avec `LANG=C.UTF-8`). K : historique (`--k historique` par défaut, c1 et c2 ; `/home/user/donnees/k/verticale` n'est employé par aucune configuration),
`verticale_04_attestees`, `verticale_04_complet`, `iconclass_04`. `k.pl` de c3 et c4 : octet pour octet ceux de 3eccd53 (SHA-256 identique dans tous les états `*_avant_*` ; seule l'`empreinte_k` du manifeste varie).
**Scripts modifiés par rapport à 3eccd53** : chemins seulement, plus `comparer.py` (la partie A couvre c1 à c5, et non c1 à c4). **Nouveaux** : `chaine_complete.sh`, `chargement_k.pl`, `synthese.py`, `comparer_selectivite.py`.
Pas d'interruption de conteneur ; aucune mesure retenue d'une exécution interrompue. Aucun test de code lancé (mission de mesure ; dépôt non modifié).

## 2. Évolution par paire 3eccd53 → 6f09031 (`evolution_par_paire.md`, section A)

| paire | réf. | c1 | c2 | c3 | c4 | c5 |
|---|---|---|---|---|---|---|
| co-022#0 (en) | `ecartee` | ehs → inconnue | ehs → inconnue | ehs → inconnue | ehs → inconnue | ehs → inconnue |
| sa-015#2 (en) | `ecartee` | **`etablie` → inconnue** | ehs → inconnue | ehs → inconnue | ehs → inconnue | ehs → inconnue |
| mn-012#3 (fr) | `inconnue` | ehs → inconnue | ehs → inconnue | (déjà `inconnue`) | (déjà `inconnue`) | ehs → inconnue |

(ehs = `etablie_sous_hypotheses`.) Aucune autre paire ne change de statut, dans aucune des cinq configurations ; les trois sont des améliorations ou des neutres au regard de la référence (deux conclusions dites fausses disparaissent, dont une inconditionnelle de c1 ; une conditionnelle « non affirmée »
disparaît). L'adaptateur (requêtes compilées) est identique pour les 216 cas à 3eccd53 (seul le temps de compilation diffère) : **le changement est dans la lecture**. Dans le résultat de lecture (`faits`), exactement 11 éléments voient une modalité passer de `affirme` à `anterieur`
(R-ANT : participe composé / proposition antérieure) : co-009#0, co-009#3, co-022 (#0, #1, #3, #4, #5, base), dc-002#4, mn-012#3, sa-015#2 (même liste dans c1 à c5). Les 8 autres sont déjà `inconnue` et le restent ; les 3 qui changent de statut sont les trois paires ci-dessus.
Aucune autre différence de `faits` ni de statut. L'effet du K (c4 → c5) est en `evolution_par_paire.md`, section B : 26 paires, toutes `inconnue` → `etablie_sous_hypotheses` (fr 18, en 8 ; réf. fr : 11 `etablie`, 3 `par_contexte`, 2 `non_certifiee`, 1 `etablie_sous_hypotheses`, 1 `inconnue`).
Conclusions injustifiées de c5 : `injustifiees_c5.md` (inconditionnelle dc-017#2 seule ; 0 conditionnelle dite fausse ; l'échantillon de 20, mêmes graine et méthode, est tiré dans une population de 26, donc différent de celui de 3eccd53).

## 3. Sélectivité c5 (pas 1, 200 fiches, 600 textes ; `selectivite.md`, `selectivite_comparaison.md`)

Même protocole que 3eccd53 (`outils/vertical/coder.pl`, `textes.json` de développement, garde-fou 300 s de mur par texte, aucun budget d'inférences). Codes conclus (`etabli` ou `conditionnel`) par texte, fr / en :

| config | langue | positif moyenne (médiane, p90, max) | négatif | indéterminé | visée conclue (positifs / autres) | part jugée correcte |
|---|---|---|---|---|---|---|
| c2 historique | fr | 110,5 (112, 150, 224) | 105,3 | 90,1 | 11 / 6 | 11 / 30 592 |
| c2 | en | 75,7 (75,5, 109, 143) (3eccd53 : 75,9, p90 110) | 70,1 | 57,5 | 13 / 3 | 13 / 20 328 (20 350) |
| c4 verticale complet | fr | 11,8 (10, 24, 37) | 11,6 | 10,1 | 7 / 2 | 7 / 3 352 |
| c4 | en | 10,2 (8, 23, 57) | 9,0 | 7,4 | 8 / 1 | 8 / 2 664 |
| **c5 Iconclass** | **fr** | **257,1 (263, 358, 524)** | 243,2 | 213,1 | 12 / 7 | 12 / 69 541 = 0,02 % |
| **c5** | **en** | **69,6 (69, 105, 137)** (3eccd53 : 69,6) | 64,2 | 53,4 | 12 / 3 | 12 / 18 714 (18 719) |

Comparaison à 3eccd53 : **identique** en c2 fr, c4 fr et en, c5 fr (mêmes sommes de codes, mêmes médianes, mêmes maxima, mêmes 8 textes fr interrompus à 300 s : 1 positif, 2 négatifs, 5 indéterminés) ; **légèrement plus bas en anglais** pour c2 (7 574 contre 7 587 codes conclus chez les positifs, 7 007 contre 7 014, 5 747 contre 5 749) et c5 (6 958 contre 6 961 ; 6 415 contre 6 417 ; 5 341 inchangé) : de l'ordre de 0,03 % à 0,2 %, direction cohérente avec la modalité `anterieur` (le codeur ne rend que des comptes : non attribué plus finement). La conclusion de 3eccd53 tient : **explosion** de codes conclus avec le K Iconclass en français (21 fois c4 ; plus de 2 fois le K historique), sans gain de rappel de la notation visée, et la référence ne juge qu'un code par texte.

## 4. Temps et mémoire (`brut/ressources_*.json` ; machine seule, un processus lourd à la fois ; 3eccd53 entre parenthèses, mesuré avec d'autres processus en parallèle)

| mesure | mur | CPU | pic RSS |
|---|---|---|---|
| **Chargement seul du K Iconclass** (`chargement_k.pl`, `brut/chargement_k_iconclass.out`) | **101 s** (1,7 min ; 110 s avec le processus) | 122 s | 2,93 Go |
| c1 mesure / appoint | 107 s (100) / 82 s (69) | 116 s | 1,76 Go / 0,68 Go |
| c2 | 87 s (291) / 79 s (68) | 95 s | 1,78 Go / 0,69 Go |
| c3 | 85 s (266) / 66 s (60) | 94 s | 1,79 Go / 0,69 Go |
| c4 | 85 s (188) / 67 s (65) | 93 s | 1,78 Go / 0,66 Go |
| **c5 mesure** | **177 s (2 686)** | 197 s (2 809) | 2,93 Go (4,06) |
| **c5 appoint** | **171 s (2 374)** | 183 s | 2,93 Go (6,81) |
| sélectivité c2 / c4 (600 textes) | 1 339 s (1 112) / 141 s (132) | | 1,77 / 0,91 Go |
| **sélectivité c5 (600 textes)** | **5 475 s = 91 min (7 861 = 131 min)** | 4 718 s | 4,18 Go (6,96) |

Le chargement du K Iconclass passe de ≈ 38 min à ≈ 1,7 min (attendu : ≈ 1,5 min). Le temps de c5 n'est plus dominé par le chargement ; noyau 15,7 s, lecture 5,6 s pour les 1494 paires (3eccd53 : 13,6 s et 4,8 s). La passe de sélectivité c5 reste longue à cause du codage lui-même
(les 8 textes fr interrompus à 300 s en pèsent 2 400 s).

## 5. Contrôles

- Appoint contre outil : 0 désaccord sur 1494 paires dans les cinq configurations (`mesures.json`).
- Mêmes cas, mêmes clés de paires qu'en 3eccd53 (`comparer.py` l'asserte) ; `resultats_*.json` : 216 cas, 1494 éléments ; `complement_*.json` : 1494 entrées.
- Réf. de développement recopiée de 3eccd53 : SHA-256 `6c7e243d4eafa7cefef38da593e2f5eb7740fe458cd2c67b8debbfc39521cb99`.
- Moteur : `moteur_modifie_localement: false`, commit 6f090316853a5b80392650dd2539a2d472b82f5d.

## 6. Défauts, limites, points d'attention

1. **K Iconclass différent de celui de 3eccd53.** Les résultats de 3eccd53 portaient `empreinte_k` `90cfde6d…` (= `iconclass_04_3dbbbbf/`, 05:34) ; celui-ci porte `7ac9188b…` (`k.pl` SHA-256 `34d8056a…`, identique octet pour octet à `iconclass_04_avant_b30bcda/`). Écart de contenu avec `iconclass_04_3dbbbbf/k.pl` : 21 lignes
   (le synset WordNet `00994449-n` « artillery fire / cannon fire », absent maintenant, avec ses `sens`, `cle`, `inclusion_k`, et les empreintes des graines et de la rédaction). Le K n'est donc pas identique « aux précédents » au sens de la mesure 3eccd53 ; il l'est aux reconstructions
   récentes. Pas de conséquence visible sur les statuts (les 3 paires qui changent sont les mêmes que dans c1 à c4, K indépendants), mais l'effet « code seul » de c5 ne s'isole pas formellement à K constant. Les `empreinte_k` de c3 et c4 changent aussi, sans changement de `k.pl`.
2. co-022#0 et sa-015#2 (conclusions conditionnelles dites fausses) disparaissent ; dc-017#2 (`cle('COLOSSEUM')`, inconditionnelle dite fausse) reste, hors périmètre.
3. Les preuves de sens absurdes du K Iconclass (§ 3 de 3eccd53) ne sont pas réexaminées ici ; 26 des 27 conditionnelles que le K Iconclass ajoute en 3eccd53 sont encore là (mn-012#3 seule disparaît) : l'échantillon commenté de 3eccd53 reste valable pour elles.
4. Le codeur ne rend que des comptes de codes (pas la liste des conditionnels) : l'attribution de la baisse anglaise de la sélectivité à R-ANT est vraisemblable, non démontrée.

## 7. Escalades

Aucune de celles prévues (aucune conclusion `etablie` nouvelle ; aucune paire ne change sans lien avec R-ANT). À l'attention de l'orchestrateur : (a) écart d'attendu : co-022#0 et sa-015#2 changent aussi en c1 ; (b) le K Iconclass de cette mesure n'est pas celui de 3eccd53 (§ 6.1).

Résultats détaillés : `synthese_tableaux.md`, `mesures.json`, `tableaux_noyau04.md`, `tableaux_c*.md`, `evolution_par_paire.md`/`.json`, `injustifiees_c5.md`/`.json`, `selectivite.md`, `selectivite_comparaison.md`, `selectivite.json`, `resultats_c*.json`, `complement_c*.json`, `brut/`, `scripts/`, `SHA256SUMS.txt`.
