# Spécification de l'outil d'extraction des candidats de K (jeu SEL)

> Rôle : `researcher`, 19/12/2026. **Spécification seulement : l'outil n'est pas écrit.** Consigne de la tâche : « si l'extraction des candidats demande
> d'écrire un outil Prolog nouveau, écris la spécification au lieu de l'outil ». C'est le cas : aucun outil existant du dépôt ne rend `sens/4` pour une liste de
> mots (vérifié : `outils/croise/sonder.pl` et `outils/mesure/*` ne rendent que des sondes liées à des graphes de référence ; `connaissances_k.pl` n'a pas de point
> d'entrée en ligne de commande). Ni un script Python qui relit `k.pl`, ni un appel `swipl -g` improvisé n'est une extraction fidèle : `sens/4` calcule les clés du
> mot (`cles_du_mot/2` : pliage de casse, `_` et `-` lus comme espaces), le mode de K et les sens ouverts ; les refaire en dehors du noyau serait une seconde
> implémentation de K (« aucune règle n'est refaite », `outils/noyau/choix_k.pl`).

## 1. Objet

Pour une liste de triplets (langue, catégorie, lemme), rendre les **candidats exacts** que le K de E7 donne sous `K:sens/4`, avec de quoi les identifier, les
dédoublonner et les relier à leurs glosses. Ces candidats sont les unités du jeu SEL (`PROTOCOLE_SEL.md`, § 3) : le jeu ne retient que les occurrences dont K admet au
moins deux sens, et ses annotateurs jugent **ces** sens-là, ni plus ni moins.

## 2. Langage et emplacement

Prolog (SWI-Prolog 11), par défaut (`docs/ARCHITECTURE_LANGAGES.md`, § 5) : manipulation de connaissances, interface native du moteur. Emplacement proposé :
`outils/sel/candidats_k.pl`, sur le modèle de `outils/croise/sonder.pl` (même chargement de K par `outils/noyau/choix_k.pl` : `options_k/3`, `valider_et_choisir_k/2`,
`k_module/2`, `k_mode_json/2`, `sortie_neuve/2`). Aucune règle de K n'est refaite. Pas de Python.

## 3. Interface

    swipl outils/sel/candidats_k.pl MOTS.tsv SORTIE_DOSSIER --k DOSSIER_K [--ecraser]

- `MOTS.tsv` : en-tête `langue<TAB>cat<TAB>lemme`, une ligne par triplet distinct, UTF-8 ; `langue` ∈ {fr, en}, `cat` ∈ {n, v, a} ; le lemme est lu comme un **atome tel quel**
  (casse et signes inclus : `K:sens/4` calcule la clé). Un triplet mal formé (langue ou catégorie inconnue, lemme vide) arrête l'outil, code 2, sans sortie partielle.
- `DOSSIER_K` : `/home/user/donnees/campagnes_1912/c5_ablations/etats/E7/k` (K nommé `k_iconclass_0_4_aat202612`, mode `complet`, empreinte de K
  `3a6e52b31ebfe78dc59ca90cdeca6b1fe7d11b63d52bc67d2ba2f064d9088596`, lue au `rapport.txt`). **Le code à employer est celui du commit 853b607** (worktree
  `/home/user/wt/E7`, ou n'importe quel commit sans modification de `oedipamaas/k/` depuis : `git diff --stat 853b607 3ad6bf3` ne rapporte que `docs/mesures/CAMPAGNE_C5_1912.md`),
  car `charger/1` recalcule la vue de K avec le code de compilation (INV-C3) et refuse une divergence.
- Un K refusé (non chargeable, usage d'essai sans `--k-essai`) arrête l'outil, code 2 : **aucun repli** vers un autre K ni vers l'adaptateur historique.
- `SORTIE_DOSSIER` doit être neuf (comme `sortie_neuve/2`).

## 4. Sorties (dans SORTIE_DOSSIER)

**`candidats_k.tsv`** (UTF-8, tabulations, en-tête, une ligne par nœud rendu par `K:sens(L, Cat, Mot, N)`, triée par (langue, cat, lemme, ordre standard des termes de N)) :

| colonne | contenu |
|---|---|
| `langue`, `cat`, `lemme` | le triplet demandé |
| `noeud` | `N` en `write_canonical` : entier (synset WordNet, convention de l'édition Prolog), atome (`'aat:300375726'`) ou `ouvert('wn30:02934594-a')` |
| `nature` | `wordnet` (entier) ; `aat` (atome `aat:…`) ; `ouvert_wordnet` (`ouvert('wn30:…')`) ; `ouvert_dbnary` (`ouvert('http://kaiko.getalp.org/dbnary/fra/__ws_N_ENTREE')`) ; `ouvert_autre` |
| `identifiant` | identifiant de ressource : pour un entier, `wn30:` + 8 chiffres + `-` + `n`, `v`, `a` ou `r` (l'inverse de `commun_k:noeud_wn/2` ; un satellite `s` est rendu `a`) ; pour `aat`, l'atome ; pour `ouvert(Id)`, `Id` |
| `fondement` | `attestee`, `postulat` ou `hypothese:<nature>` : le fondement rendu par `K:fondement(sens(L,Cat,Mot,N), F)` (une solution exactement, INV-K1), sans sa provenance |
| `ressources` | facultatif : les ressources des lexicalisations qui fondent le nœud pour ce mot (`wolf`, `dbnary_fr`, `wordnet30`, `aat`), triées, séparées par `+`. Si l'interface de K ne l'expose pas, **écrire `NA` et le dire dans le manifeste** : ne pas reconstruire par une lecture du texte de `k.pl` |

**`mots_k.tsv`** : `langue, cat, lemme, n_sens` pour **chaque** triplet demandé, y compris `0` (mot inconnu de K : le repli D20 du noyau n'est pas un candidat ; `lexique_partiel` et
`retenu/3` ne sont pas des sens). `n_sens` est le nombre de lignes du triplet dans `candidats_k.tsv` (contrôlé par l'outil).

**`MANIFESTE_candidats.json`** : `test: false` ; nom et version de l'outil ; commit du code ; chemin de K ; `empreinte_k` (celle de `manifeste.pl`) ; `K:version/1`, `K:mode/1`,
`K:usage/1` ; empreinte SHA-256 de `MOTS.tsv`, de `candidats_k.tsv`, de `mots_k.tsv` ; date ; durée ; pic de mémoire ; nombre de triplets et de lignes.

## 5. Contrôles et critères d'acceptation

1. **Fidélité** : pour tout triplet, l'ensemble des nœuds est exactement `findall(N, K:sens(L,Cat,Mot,N), Ns0), sort(Ns0, Ns)` (aucun filtrage, ni des sens ouverts, ni de l'AAT, ni des sens
   qui partagent un identifiant) ; le dédoublonnage des fiches (un même synset sous un entier et sous `ouvert(…)`) est fait **par le consommateur** (`pilote_tirer.py`), pas par l'outil.
2. **Déterminisme** : deux exécutions rendent des fichiers identiques octet pour octet (hors `MANIFESTE_candidats.json`, dont les champs de date et de durée sont isolés dans une clé `execution`).
3. **Cohérence avec l'existant** (contrôle de plausibilité, non d'exhaustivité ; la sémantique exacte de `s0` n'est pas vérifiée ici) : sur le sous-ensemble des triplets qui figurent dans `…/E7/alternatives.jsonl` (champs `w`, `cat`, `lq`, `alts[].s0`), chaque `s0` (synset) doit appartenir aux
   candidats du triplet correspondant ; toute absence est rapportée, avec le triplet (une absence est un défaut de l'outil ou une divergence à escalader, jamais à corriger dans le test).
4. **Mots limites** : un lemme avec trait d'union ou apostrophe, un lemme inconnu (`n_sens = 0`), un lemme à plus de 100 sens (fr, p. ex. `cheval`, `charge`) rendent des sorties cohérentes avec `n_sens`.
5. **Refus** : K non chargeable → code 2, aucun fichier écrit ; dossier de sortie existant → code 2 ; triplet mal formé → code 2.
6. **Tests** (`tests/`, écrits par `test-engineer` d'après cette spécification, non par l'implémenteur) : les points 1 à 5 sur un petit K de test du dépôt (pas le K de E7, trop lourd pour la CI), plus un test
   de non-régression de l'ordre.

## 6. Coût attendu

Le chargement de K (lecture sûre, 387 Mo, `verifier_vue_recalculee`) a un **pic de mémoire de 6,6 Go** d'après `connaissances_k.pl` (commentaire de `charger/1`) ; la machine a 15 Go ; **une seule exécution à la
fois**. Le temps de chargement n'est pas mesuré (la construction de K de E7 a pris 669 s, `logs/k.code`). Les interrogations sont négligeables (mémo des clés) : quelques dizaines de milliers de triplets
tiennent dans une exécution. Pour le jeu principal : environ 8 000 textes de réservoir donnent au plus quelques dizaines de milliers de triplets distincts.

## 7. Ce que cette spécification ne couvre pas

- Les glosses (WordNet, DBnary, libellés AAT) : `scripts/gloses.py` les lit dans les ressources du projet (Python, préparation de données, hors moteur).
- Le tirage et les feuilles : `scripts/pilote_tirer.py` (pilote), et à écrire pour le jeu principal après ratification de `PROTOCOLE_SEL.md`.
- L'alignement acception DBnary → synset : **K ne le porte pas** (le vote de `vote/6` est au niveau de l'entrée). Seuls les sens ouverts issus de DBnary (`ouvert_dbnary`) sont alignés sur une acception.
