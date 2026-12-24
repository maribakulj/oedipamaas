# Lignes de base lexicales du banc comparatif (lot 1)

Protocole : `docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md`, § 2.2 (L0), § 2.3 (L1a, L1b), § 2.7 (univers U-tout) ; format
commun des sorties : `FORMAT_SORTIE.md` (dossier de données du banc). Langage : Python, justifié au § 9.1 du protocole
(expérimentation et mesure, indépendance envers le moteur). **Aucun code du moteur n'est importé** ; seul le binaire
UDPipe 1 (programme externe, mêmes modèles et mêmes options de tokenisation et d'étiquetage que le moteur) est appelé.
Bibliothèque standard seulement ; aucune dépendance nouvelle.

## Lancer

    python3 lancer_lexicales.py [--iconclass DIR] [--textes FICHIER] [--sortie DIR] [--cache DIR]
                                [--udpipe BINAIRE] [--modeles DIR] [--temps-fige]

Défauts : données sous `/home/user/donnees/` ; sortie `banc_comparatif/lot1/` ; le binaire et les modèles peuvent aussi
se donner par `UDPIPE_BINAIRE` et `UDPIPE_MODELES`. `--temps-fige` écrit 0 dans les temps des `.textes.jsonl`
(contrôle d'identité à l'octet de deux exécutions).

Sorties : `L0.jsonl`, `L1a.jsonl`, `L1b.jsonl` et leurs `.textes.jsonl`, `univers_tout.txt`, `MANIFESTE.json`,
`rapport.md`, `cache_lemmes/` (lemmatisation des libellés et mots-clés Iconclass, avec empreinte du modèle, du binaire et
des chaînes). Deux exécutions donnent des fichiers identiques à l'octet, hors temps (`temps_cpu`, `temps_mur`),
`MANIFESTE.json` (durée) et `rapport.md`.

## Modules

| module | rôle |
|---|---|
| `lemmes.py` | appel d'UDPipe, cache disque, lemmes de contenu (NOUN, PROPN, ADJ, VERB ; minuscule ; mots vides figés) |
| `iconclass.py` | lecture de notations.txt, libellés, mots-clés ; univers U-tout ; parents et ancêtres |
| `l0_appui_lexical.py` | L0 : appui lexical direct, score = somme des IDF |
| `l1_bm25.py` | L1a et L1b : BM25 (k1 = 1,2 ; b = 0,75) ; 200 premières notations |
| `preparation.py` | documents, appuis et comptes par langue |
| `lancer_lexicales.py` | point d'entrée, écriture des sorties, manifeste, rapport |

## Lectures retenues là où la consigne laisse un choix

Chaque lecture est aussi citée dans l'en-tête du module concerné.

- Ancêtres : toutes les notations qui listent la notation dans leur champ `C` de notations.txt, en fermeture
  transitive (une notation peut avoir plusieurs parents).
- Mot-clé de plusieurs mots (L0) : lemme de son dernier NOUN/PROPN. Noyau du libellé : premier NOUN/PROPN du libellé
  (« de tête » lu comme « premier nom », sans analyse en dépendances).
- L0 : aucun libellé de repli anglais ; aucune coupure à 200 couples. L1 : repli anglais pour le libellé seulement.
- BM25 : requête = lemmes distincts du texte ; N et avgdl sur tout l'univers.
- Tri des fichiers : (langue, fiche, type_de_texte) en ordre lexicographique des chaînes, puis rang.
- Lemmes sans aucune lettre écartés (symboles mal étiquetés).

Tests : `python3 -m pytest -q outils/comparaisons/tests` (UDPipe requis pour le test de bout en bout).

# Lot 5 : pool, tirage, feuilles aveugles, hybrides et estimateur

Protocole : `docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md`, § 1.2, § 2.1, § 2.7, § 3.1 à § 3.5, § 4.1. Python, justifié au
§ 9.1. Aucun code du moteur n'est importé ; bibliothèque standard ; aucun appel réseau. Les sorties (textes, feuilles,
pool) sont des données : elles vont sous `/home/user/donnees/`, jamais dans le dépôt.

| module | rôle |
|---|---|
| `pool.py` | ensemble commun, hybrides H1 à H3, pool et tirage, réemploi c5, textes annotés et plafond, feuilles, clé, rapport, manifeste |
| `estimation_pool.py` | précision pondérée (Horvitz-Thompson par ratio) et justes estimés, par système, seuil de rang et langue ; borne de décision selon le plan et bootstrap par texte descriptif, par famille |

## Lancer

    python3 pool.py --c5 DIR/c5_ablations --sortie DOSSIER [--O F] [--L0 F] [--L1a F] [--L1b F] [--textes F]
                    [--univers-tout F] [--univers-k F] [--iconclass DIR] [--textes-par-langue 10] [--plafond 4000]
                    [--graine 20261220] [--reemploi PREC_DOSSIER JUGEMENTS [JUGEMENTS ...]] [--sel FICHIER]
    python3 estimation_pool.py --dossier DOSSIER --jugements F [F ...] --sortie RESULTATS.json
                    [--univers u_tout|u_k] [--seuils 10,50,200]
                    [--famille PREFIXE]... [--repliques 10000] [--graine 20261220] [--plan-probabilites-egales VUE]

`--sortie` doit être absent ou vide. Une entrée incohérente arrête l'outil (code 1, message sur la sortie d'erreur).

## Entrées

- Systèmes `O`, `L0`, `L1a`, `L1b` : `<nom>.jsonl` et son compagnon `<nom>.textes.jsonl` au même endroit
  (`FORMAT_SORTIE.md`). Contrôles : univers U-tout, rangs contigus, tri par score puis notation, comptes annoncés.
- `--textes` : corpus (`textes_c5.json`). `--univers-tout`, `--univers-k` : une notation par ligne.
- `--c5` : dossier `c5_ablations/` extrait de `campagnes_1912_prive.tar.xz`. Fichiers lus : `reference.json`,
  `echantillon/cle.json`, `echantillon/reemplois.json`, `feuilles/fr.json`, `feuilles/en.json` (contrôle : le texte jugé
  est à l'octet celui du corpus) et `etats/E0/textes_exclus_1412.json` (périmètre comparable de T-c5 : 292 + 100).
- `--iconclass` : `notations.txt` et `txt/<langue>/`.
- `--reemploi` (répétable) : sortie d'une exécution précédente et ses jugements adjugés (mêmes formats que
  l'estimateur). Fichiers lus : `cle/cle.jsonl`, `feuilles/feuille_*.jsonl`, `pool.jsonl`.
- `--sel` : fichier `cle/sel.hex` d'une exécution, pour la rejouer à l'identique.

Arrêts sans écriture (pas de valeur par défaut) : ligne O sans `niveau`, `s1_b2` ou `classe_d_usage` ; aucun libellé
dans `txt/<langue>/` (langues des textes et anglais) ; plafond qui ne laisse aucun texte dans une langue (k_L = 0), ou pool vide ; notation de U-K
hors U-tout sans clé ni parenthèse (celles-là sont hors U-tout par définition, § 2.7) ; U-K vide alors que O conclut des codes ; `--sel` mal formé ; `--reemploi` incomplet ou incohérent.

## Sorties du dossier

| fichier | contenu |
|---|---|
| `pool.jsonl` | un couple tiré par ligne : `langue`, `fiche`, `type_de_texte`, `notation`, `rangs` {système: rang}, `rangs_u_k`, `o_c`, `probabilite`, `probabilite_fraction`, `tire_par`, `reemploi`, `jugement` (null ou {reponse, specificite, origine}), `id` (null si réemploi) |
| `feuilles/feuille_<langue>.jsonl` | un texte par ligne : `texte_id`, `langue`, `texte`, `couples` [{`id`, `notation`, `libelle_langue_du_texte`, `libelle_en`, `ancetres` [{`notation`, `libelle_langue_du_texte`, `libelle_en`}]}] |
| `feuilles/CONSIGNE.txt` | la consigne de c5 (« Question et réponses ») et le format de réponse, en entier ; aucun texte de notice |
| `cle/cle.jsonl` | un couple des feuilles par ligne : `id`, `texte_id`, texte, `notation`, `systemes`, `rangs`, `rangs_u_k`, `o_c`, `tire_par`, `probabilite`, `probabilite_fraction` |
| `hybrides/H1.jsonl`, `H2`, `H3` et `.textes.jsonl` | format commun, sur tout l'ensemble commun ; `temps_cpu` et `temps_mur` sont null (non mesurés) |
| `cle/sel.hex` | sel secret de l'exécution (32 octets en hexadécimal) ; ne sort jamais avec les feuilles |
| `rapport_pool.json` | tailles par texte, langue et système ; nouveaux, réemplois ; k_L, N_L, taille moyenne et part du plafond par langue ; taille attendue et réalisée ; textes exclus et raisons ; textes retirés par le plafond ; vue O-c ; c5 ; exécutions précédentes |
| `MANIFESTE.json` | sha256 des entrées, du code et des sorties ; commit ; configuration |

**Ne remettre aux annotateurs qu'une copie de `feuilles/`**, dans leur propre dossier : `pool.jsonl`, `cle/` (dont le
sel) et les autres fichiers disent les systèmes. Ils ne doivent avoir accès ni à la sortie de l'outil, ni au code.

## Règles de calcul

- Probabilité par système et par rang : 1 (rangs 1 à 10), 1/5 (11 à 50), 1/20 (51 à 200), 1/100 au-delà ; 1 pour toute
  la vue O-c. Couple : 1 − produit des (1 − p), sur les sept listes O, L0, L1a, L1b, H1, H2, H3 (fraction exacte).
  Les hybrides comptent comme des systèmes dans l'union (§ 3.2 et § 3.5 : chaque hybride a sa strate).
- Tirage, indépendant par système : u = 64 premiers bits de SHA-256 de la liste JSON compacte
  `[graine,"tirage",systeme,langue,fiche,type_de_texte,notation]` ; retenu si u / 2^64 < p. Un texte ajouté ne change pas
  le tirage des autres.
- Ordre des textes : tri par SHA-256 de `[graine,"ordre-textes",langue,fiche,type_de_texte]`. On prend les k_L premiers
  de chaque langue L dans l'ensemble commun, entrelacés (en, fr, …).
- Tirage du jeu indépendant : hors de cet outil. Le plan de `outils/qualification/tirer_jeu_independant.py` n'est pas
  vérifié ; ce script ne sert à aucun tirage de qualification tant que ce point reste ouvert (§ 7.3 du protocole).
- Plafond (§ 3.2, « le nombre de textes est réduit avant le tirage ») : il s'applique à chaque exécution (`--plafond`,
  défaut 4 000) et porte sur la taille **attendue** (somme des probabilités d'inclusion des couples nouveaux, réemplois
  c5 et exécutions précédentes déduits). Le nombre de textes par langue est fixé avant le tirage, sans regarder la taille
  des textes tirés :
  - part_L = plafond × textes_par_langue / somme des textes_par_langue, soit plafond / nombre de langues de l'ensemble
    commun (la demande est la même dans chaque langue) ;
  - m_L = moyenne des tailles attendues des N_L textes de L de **tout** l'ensemble commun ;
  - k_L = min(textes_par_langue, N_L, partie entière de part_L / m_L). Si m_L = 0, le plafond ne borne pas L. La part
    qu'une langue n'emploie pas n'est pas reportée sur une autre. k_L = 0 dans une langue : arrêt.

  Puis tirage aléatoire simple de k_L textes de L (les k_L premiers de l'ordre ci-dessus) : la fraction de tirage k_L/N_L
  est exacte (exécution sans `--reemploi` ; voir la limite ci-dessous). Le tirage des couples ne porte que sur ces textes
  et ne retire rien après coup ; les profondeurs ne changent jamais. La taille attendue des textes retenus, comme la
  taille réalisée, **peut dépasser le plafond** (textes plus gros que la moyenne, hasard des couples) : elles sont
  déclarées au rapport, jamais rognées. Le plafond n'est borné qu'en moyenne sur les ordres de textes. Le rapport donne
  k_L, N_L, m_L et part_L (`selection_des_textes`), la taille attendue des textes retenus (`taille_attendue`,
  `couples_nouveaux_attendus`) et la réalisée (`taille_realisee`).

  Règle antérieure, abandonnée : on parcourait l'entrelacement et on s'arrêtait avant que la taille attendue cumulée
  dépasse le plafond. La taille attendue ne le dépassait jamais, mais l'arrêt dépendait de la taille des textes tirés :
  près du plafond, les grands textes étaient annotés moins souvent que la fraction déclarée (simulation : z = −5,9), et
  les poids d'inclusion déclarés étaient faux.
- Identifiants opaques et ordres des feuilles : HMAC-SHA256, sous un sel secret, de `[graine,type,...]` (`id`,
  `texte`, `ordre`, `ordre-feuille`). Le sel (32 octets de l'aléa du système) est tiré à chaque exécution et écrit dans
  `cle/sel.hex` ; `--sel` le reprend. Le **tirage** ne dépend pas du sel : graine publique, reproductible par tous. Deux
  appels de `construire` sans `sel` dans un même processus partagent le sel de ce processus. Pour les mêmes entrées, le
  même code et le même sel, toute la sortie est identique à l'octet.
- Réemploi d'une exécution précédente (§ 3.1) : comme c5. Tout couple de ses feuilles doit être jugé, rien d'autre ;
  texte à l'octet et notation contrôlés ; origine `lot5:<12 chiffres de l'empreinte de sa clé>` ; couple jugé deux fois :
  arrêt. Si elle avait elle-même repris des jugements, donner aussi l'exécution qui les a fait annoter.
- Réemploi c5 : seulement pour les couples tirés (identité : langue, fiche, type_de_texte, notation). Un couple jugé
  dans c5 mais non tiré n'est pas compté (il biaiserait l'estimateur).
- Estimateur : J(s, t) = somme des 1/π des justes du pool que s classe au rang ≤ t ; P = J / somme des 1/π des justes et
  faux. Large (mesure principale) : `trop_generale` juste ; stricte : faux. `indecidable` exclu et compté. La vue O-c est
  un point (`seuil` null). Tout couple du pool sans jugement, ou tout jugement sans couple, est une erreur.
- Langues : le rapport principal est **par langue**. La ligne `globale` pondère en plus chaque texte annoté par
  l'inverse de sa fraction de tirage dans sa langue (textes de l'ensemble commun de la langue / textes annotés de la
  langue) ; ses totaux estimés portent donc sur l'ensemble commun (`textes_representes`), et elle donne les poids
  (`poids_des_textes`). Si une langue de l'ensemble commun n'a aucun texte annoté, ses estimations sont null
  (`langues_non_representees`). La somme sans pondération des textes est la ligne `globale_somme_brute`. La fonction
  `estimer` appelée sans `ensemble_commun` prend les textes passés pour l'ensemble entier (poids 1) ; la ligne de
  commande le lit toujours dans `rapport_pool.json`.
- Sortie : {`univers`, `rapport_principal`, `ensemble_commun`, `lignes` [{`systeme`, `langue` (`en`, `fr`, `globale`,
  `globale_somme_brute`), `seuil`, `textes`, `textes_representes`, `couples_juges`, `indecidables`,
  `indecidables_estimes`, `codes_estimes`, `justes_estimes_stricts`, `justes_estimes_larges`,
  `justes_stricts_pour_100_textes`, `justes_larges_pour_100_textes`, `precision_stricte`, `precision_large`}]},
  et `empreintes` : sha256 de `pool.jsonl`, de `rapport_pool.json` et de chaque fichier de jugements.
- Jugements d'entrée : JSON {id: {reponse, specificite}}, liste JSON ou JSONL d'objets {id, reponse, specificite}.

Fonctions publiques : `probabilite_rang`, `probabilite_union`, `tire`, `vue_c`, `candidats_du_texte`, `pool_du_texte`,
`hybrides_du_texte`, `ensemble_commun`, `ordre_textes`, `taille_attendue`, `quotas_textes`, `selectionner_textes`, `charger_c5`, `feuilles_et_cle`,
`lire_jugements`, `charger_execution`, `lire_sel`, `construire` (`pool.py`) ; `joindre`, `estimer`
(`estimation_pool.py`, qui réexporte `lire_jugements`).

## Intervalles selon le plan de tirage (protocole § 7.2 et § 7.3, version du commit b0c8ce03)

La sortie de `estimation_pool.py` gagne la clé `intervalles` ; les autres clés ne changent pas. Fonctions publiques :
`intervalles`, `niveaux`, `multiplicites`, `strates_des_textes`, `quantile`, `famille_n3`,
`clopper_pearson_inferieure`, `clopper_pearson_superieure`, `beta_incomplete_regularisee`, `quantile_beta`.

- **Borne de décision** (`borne_inferieure_95`, § 7.3) : borne unilatérale de Clopper-Pearson sur la **taille
  effective** n' = n / d et les **erreurs effectives** e' = n' × (1 − p), quantile 5 % de Beta(n' − e', e' + 1), avec p
  l'estimation pondérée, n le nombre de couples jugés juste ou fausse et l'**effet de plan**
  d = n × Σ_t W_t² / (Σ_t W_t)², W_t étant la somme des poids (inverses des probabilités d'inclusion) des codes jugés du
  texte t dans la cellule (pour `globale`, fraction de tirage des textes comprise, comme dans p). À poids égaux,
  d = Σ m_t² / n (m_t : couples jugés du texte t) ; à un code par texte, d est l'effet de plan de Kish des poids. d ne
  dépend pas des jugements : la borne ne monte jamais quand un juste devient faux. Un code par texte et poids égaux :
  d = 1 ; 10 textes de 20 codes : d = 20, n' = 10, et aucun niveau ; un code de poids écrasant : n' presque 1.
  `borne_superieure_95` (R3) : symétrique, quantile 95 % de Beta(n' − e' + 1, e'). La fonction bêta incomplète
  est écrite dans le module (fraction continue), le quantile par bissection : bibliothèque standard seulement.
- **Bootstrap par texte, descriptif** (`percentile_5`, `percentile_95`, `bilaterale_95`) : publié, il ne décide pas.
  Dans chaque strate du tirage des textes, on tire avec remise autant de textes annotés que la strate en a, avec tous
  leurs couples jugés et leurs poids 1/π ; l'estimateur par ratio (strict et large) est recalculé à chaque réplique.
  `pool.py` ne stratifie le tirage que par **langue** : c'est la seule strate (le genre et T-réel ne sont pas
  enregistrés). Graine publique 20261220, 10 000 répliques ; la suite de chaque strate ne dépend que de la graine et de la
  strate. Quantiles au rang le plus proche (percentile 5 et 95 ; 2,5 et 97,5 pour information). Répliques toutes égales
  (par exemple aucune erreur) : `degenere` vrai, percentiles à `null` (§ 4.3 : aucun intervalle de largeur nulle) ; la
  borne de décision est inchangée.
- **Cellules** : famille (préfixes `--famille`, sinon les familles N3 du pool : deux chiffres et une lettre ; les couples
  d'une autre forme sont comptés dans `couples_sans_famille_N3`) × système (liste entière, `seuil` null ; plus chaque rang
  de `--seuils`) ou vue O-c × langue, plus `globale` (pondérée par la fraction de tirage). Champs : `famille`, `systeme`,
  `seuil`, `langue`, `textes_du_tirage`, `textes` (avec au moins un couple jugé juste ou fausse), `couples`,
  `indecidables`, `langues_non_representees`, `stricte` et `large` {`estimation`, `borne_inferieure_95`,
  `borne_superieure_95`, `percentile_5`, `percentile_95`, `bilaterale_95`, `effet_de_plan`, `taille_effective`,
  `erreurs_effectives`, `degenere`, `repliques_sans_code`, `clopper_pearson` {`justes`, `n`, `borne_inferieure_95`,
  `etiquette`}}, `niveau_B`, `raison_niveau_B`, `niveau_A`, `raison_niveau_A`, `probabilites_egales`,
  `statut_niveaux`. `clopper_pearson` reste le repère sur les comptes bruts, qui ne décide pas.
- **Niveaux** : critère R1 seul, sur la borne de décision de la précision stricte (B : ≥ 0,92 ; A : ≥ 0,95), sans seuil
  séparé sur n'. Ce n'est pas la qualification d'une famille (R2 à R9, jeu indépendant, § 7.1). La ligne `globale` n'a
  jamais de niveau. Aucune tolérance sur les seuils.
- **Statut des niveaux** (§ 7.3) : sans déclaration du plan, tous les niveaux sont indicatifs ; l'égalité observée des π
  est nécessaire, pas suffisante. La déclaration est `--plan-probabilites-egales VUE`
  (`plan_probabilites_egales="VUE"`) : « la vue nommée a été tirée à probabilités égales, un code par texte, par une
  procédure qui le garantit ». VUE est un système des lignes (`O`, `L0`, `L1a`, `L1b`, `H1`, `H2`, `H3`, `O-c`) pour la
  liste entière (`seuil` null), ou `SYSTEME@SEUIL` avec un des rangs de `--seuils` (`O-c` n'a pas de seuil). Une vue
  qu'aucune ligne ne porte, ou une valeur qui n'est pas un nom de vue (un booléen, par exemple) : `Erreur`. La vue
  déclarée est enregistrée dans `methode.plan_probabilites_egales` (`null` sans déclaration).
  - **Portée** : seules les lignes de la vue déclarée (même système et même seuil : `L0` ne couvre pas `L0@10`, ni
    l'inverse) peuvent être `"decisionnel"` ; toutes les autres restent indicatives sur cet échantillon.
  - `probabilites_egales` est vrai quand tous les codes décidés (juste ou fausse) de la cellule ont la même probabilité
    d'inclusion π (comparaison exacte en fractions), `null` sans code décidé. `statut_niveaux` vaut `"decisionnel"` si la
    ligne est de la vue déclarée et `probabilites_egales` vrai, `"indicatif"` sinon, `null` sans code décidé et pour la
    ligne `globale`.
  - **Un échantillon tiré dans une seule vue** : la déclaration est réservée à un échantillon de qualification tiré
    dans la seule vue nommée, un seul tirage. Tout code du pool (toutes familles, y compris celles exclues par
    `--famille`, toutes langues, indécidables compris) doit appartenir à cette vue : son système figure dans les rangs du code (ceux de l'univers choisi) avec un rang ≤ seuil s'il y en a un ;
    pour `O-c`, `o_c` vrai et O présent. Sinon `Erreur` (« code hors de la vue déclarée »), sans repli. **Conséquence
    assumée** : un pool qui réunit des tirages de plusieurs vues ne peut pas être déclaré.
  - **Cellules contrôlées**, réunion de deux ensembles : (1) chaque famille demandée en sortie (`--famille`, quel que
    soit son niveau : `25`, `2`, `31`, `25F`… ; sans l'option, les familles N3 du pool) × langue ; (2) chaque famille
    N3 du pool × langue, qu'elle soit sortie ou non. Des π différents entre les codes d'une cellule (indécidables
    compris) contredisent aussi la déclaration : `Erreur`, sans repli. Un code sans famille N3 est contrôlé par (1) dès
    qu'une famille demandée le contient. Des π différents sont admis entre langues, et entre familles qu'aucune famille
    demandée ne réunit. **Limite** (identique à main) : sans `--famille`, ou hors de toute famille demandée, un code
    sans famille N3 n'entre dans aucune ligne et son π n'est pas contrôlé ; il reste soumis au contrôle d'appartenance
    à la vue déclarée, et n'ouvre aucun statut `"decisionnel"`.
  - **Option non répétable** : `--plan-probabilites-egales` donnée deux fois, même avec la même vue, est une erreur.
  - Seul un statut `"decisionnel"` permet une décision de qualification ; les niveaux sont émis tels quels dans les deux
    cas. Ces contrôles sont nécessaires, pas suffisants : la déclaration elle-même (vue tirée et un
    code par texte compris) n'est pas vérifiée au-delà ; un échantillon tiré dans une autre vue, dont tous les codes
    appartiennent à la vue nommée, est admis.
- **Probabilités d'inclusion** : π doit être un nombre fini, non booléen, avec 0 < π ≤ 1 ; sinon `Erreur`.
- **Répliques sans aucun couple de la cellule** : précision non définie, hors des quantiles, comptées. Avec moins de deux
  répliques définies, pas de percentiles (la borne de décision reste calculée).
- **Limite de la borne de décision : poids inégaux liés au verdict.** La formule de Kish suppose les poids sans lien
  avec la justesse. Si les erreurs se concentrent dans les codes de fort poids, peu nombreux à être tirés, la borne est
  optimiste, sans borne générale (construction : jusqu'à 90 % de qualifications à tort ; les niveaux sont alors
  `"indicatif"`). Exemple calculé, un code par texte : 200 textes de poids 1 tous justes, 12 textes représentant
  la moitié du poids et justes à 80 % (précision réelle 0,90) : le niveau B est attribué dans environ 7 % des tirages
  (ces 12 codes tous justes), au lieu d'au plus 5 %. Une probabilité d'inclusion commune évite ce cas.

Non calculés : R2 (par genre : le genre n'est pas enregistré), R3 (sûreté : les jugements ne disent pas si un faux porte
sur une entité niée ou absente), R4 (traçabilité) ; l'intervalle du nombre absolu de justes (§ 7.4) ; la borne de Wilson
par strate du § 4.3.

## Limite déclarée

- **H2** : « absent de L1b » = hors des 200 rangs de L1b. Un code de O-tout dans ce cas est placé après ceux qui y sont,
  par score ordinal puis notation (scores écrits −1, −2, …, sous tout score BM25) : son score BM25 n'est pas connu
  au-delà du rang 200, cet ordre n'est pas celui que BM25 lui donnerait.
- **Réemploi du 14/12** : `reemplois.json` ne porte pas le texte, et `c5_ablations/` n'a pas les feuilles du 14/12. Le
  texte est contrôlé à l'octet quand une feuille de c5 porte le même texte ; sinon le couple est réemployé et listé au
  rapport (`c5.reemplois_1412_texte_non_controle`).
- **Plafond après une exécution précédente** : m_L suit la même formule, sur tout l'ensemble commun, textes déjà tirés
  compris. Un couple jugé (c5 ou exécution précédente) y compte pour 0 ; un candidat d'un texte déjà tiré qui n'a pas été
  tiré compte encore pour sa probabilité, alors qu'il ne le sera pas à graine et listes égales. m_L est alors surestimée :
  k_L plus petit, jamais plus grand, que si ces candidats comptaient pour 0. À graine égale, l'ordre des textes est le
  même et les textes déjà tirés sont repris en tête. Comme m_L dépend alors des couples jugés, donc des textes tirés à
  l'exécution précédente, **l'exactitude de la fraction k_L/N_L n'est pas établie avec `--reemploi`** (non simulé).
- **Tirage public** : qui aurait le code, les sorties ou le corpus pourrait, malgré le sel, inférer statistiquement des
  propriétés d'un texte d'après les couples tirés (les probabilités < 1 se recalculent). Le sel protège les
  identifiants et les ordres ; l'isolement de l'annotateur reste nécessaire.

## Choix provisoires, à confirmer

1. **Vue O-c** : niveau 2 ou 3, ou `s1_b2`, ou classe `appui_lexical_direct` (union). `a_pref_rang` manquant : la vue (c)
   reste au niveau 3, les niveaux 2 et 4 n'existent pas. Les désaccords entre critères sont comptés au rapport.
2. **Identité c5** : (langue, fiche, type_de_texte, notation), textes contrôlés à l'octet. Les jugements du 14/12 non
   repris par c5 ne sont pas réemployés.
3. **U-K** : `univers_k.txt` (union des langues, `compilee` ou `partielle`), non U-K par langue.
4. **Rangs dans U-K** (`--univers u_k`) : renumérotés dans la liste restreinte à U-K ; le tirage et π restent ceux des
   listes complètes.
5. **Textes du pilote** : tirés dans l'ensemble commun, sans stratification par type de texte.
6. **Feuilles** : libellés et ancêtres comme c5 ; ancêtres = tous les parents de `notations.txt` (c5 prenait l'arbre
   canonique) ; libellé absent dans la langue : null.

## Non couvert

- **N exact** du § 4.1 (codes émis par 100 textes, comptés sur les listes complètes) : `codes_estimes` n'est qu'une
  estimation Horvitz-Thompson. À rendre au lot 8.
- **Vues O-rang, O-exploitable, O-établie** (§ 2.1 ; comparaisons du § 4.3) : `pool.jsonl` ne porte ni niveau ni statut.
  Lot 8.
- **Référence ouverte** et rappel (§ 3.3).
- **T-réel** (§ 1.1) : seul T-c5 est lu.
- Intervalles des courbes et des comparaisons du § 4.3 (lot 8 ; seuls les intervalles de précision du § 7.3 sont
  calculés), appariement « au même N », strates du tirage humain (§ 3.5 ; `cle.jsonl` donne les systèmes d'origine),
  partition de réglage (§ 3.3).
- Le plafond vaut pour une exécution : une campagne qui suit le pilote passe `--reemploi` (le pilote et ses jugements)
  et un `--plafond` diminué des couples déjà annotés.
