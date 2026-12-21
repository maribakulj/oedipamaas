# Mesurer les performances du moteur (§ 4.8 du protocole du banc comparatif)

Trois outils, dans `outils/comparaisons/` :

| fichier | rôle |
|---|---|
| `mesurer_performances.sh` | lance la commande du moteur avec la mesure par étape (`OEDIPAMAAS_MESURE_ETAPES=1`, `docs/MESURE_ETAPES.md`) et les outils de mesure, range tout sous `--sortie`, appelle l'agrégateur |
| `mesurer_variantes_codage.pl` | le codage seul sous une variante : index des requêtes (`indexe` contre `exhaustif`) ou caches du noyau (`memo(non)`) |
| `agreger_mesures.pl` | lit les fichiers bruts, écrit `rapport.json` et `tableau.md` ; ce qui n'a pas été mesuré est écrit `non_mesure` avec sa raison |

Le shell est un enchaînement de commandes et de chronomètres ; le calcul (médianes, centiles, efficacité, identité des sorties, rendement, coût) est en Prolog.
Aucun fichier du moteur n'est modifié ; la variante « qlf absent » travaille sur une copie de la base.

## Utilisation

    outils/comparaisons/mesurer_performances.sh --base BASE --k DOSSIER_K --textes TEXTES.jsonl --sortie DOSSIER \
        [--blocs "serie parallele qlf variantes construction"] [--repetitions 3] [--processus "1 2 4"] \
        [--tarif T --devise EUR --date-tarif AAAA-MM-JJ] [--precision P] \
        [--construction-base 'CMD'] [--construction-k 'CMD'] [--essai] [--tolerer-charge]

Relancer seulement l'agrégation sur un dossier de mesures existant (aucun moteur, aucune mesure) :

    outils/comparaisons/mesurer_performances.sh --agreger-seulement DOSSIER      # ou : swipl outils/comparaisons/agreger_mesures.pl DOSSIER

`TEXTES.jsonl` : un document par ligne, au format d'entrée de la commande (`id`, `texte`, `langue`, `genre` facultatif). Variables du moteur
(`OEDIPAMAAS_UDPIPE`, `OEDIPAMAAS_MODELES`, `OEDIPAMAAS_INDEX_PERIME`, …) transmises telles quelles. Le script refuse de démarrer si la charge de
la machine dépasse 0,5 (le protocole demande une machine sans autre charge) ; `--tolerer-charge` mesure quand même et marque
`machine_chargee: true` dans `parametres.json`. `--essai` : les 3 premiers textes, une répétition. Un seul processus lourd à la fois, sauf
dans le bloc `parallele`.

## Les grandeurs du tableau du § 4.8 et d'où elles viennent

| grandeur | bloc | source |
|---|---|---|
| temps par document : CPU et mur, médiane, 95e centile, maximum, par langue et par genre ; interrompus à part | `serie` | `s.mesures_etapes.jsonl` (enregistrement `document` + part de l'analyseur du lot de sa langue) ; la langue et le genre viennent de l'entrée |
| débit en lot : textes par heure et par cœur (en régime, de bout en bout) | `serie` | somme des CPU par document ; CPU `/usr/bin/time -v` du processus entier |
| débit par machine | `parallele` | textes / mur de l'ensemble des processus |
| mémoire : pic résident, mémoire au repos après chargement | `serie` | `Maximum resident set size` de `/usr/bin/time -v` ; `VmRSS`/`VmHWM` de `/proc/self/status` (enregistrements `chargement`, `lot_fin`) |
| coût de compilation initiale : temps, mémoire, taille des fichiers | `construction` | les commandes données, chronométrées ; `find -printf '%s %p'` du dossier produit. Sans commande : `non_mesure`. Le coût de **chargement** de K et de la base est toujours mesuré (`chargement_k`, `chargement`) |
| coût par étape : lecteur, noyau (et indexation, raisonnement, vérification), sélection (et écriture), analyseur à part | `serie` | `s.mesures_etapes.jsonl` : CPU, inférences, mur |
| parallélisation 1, 2, 4… : débit, efficacité = débit / (débit à 1 × P), identité des sorties (I9) | `parallele` | le lot est coupé en P tranches (une ligne sur P) ; les lignes réunies, sans `couts_ms`, sont comparées à celles de la série |
| index des requêtes, caches du noyau, une option à la fois | `variantes` | `mesurer_variantes_codage.pl` : défaut (`indexe`), `exhaustif`, `memo_non`, mêmes textes ; rapport des CPU et comparaison des empreintes des codes |
| `.qlf` contre sources | `qlf` | un lot sur une copie de la base sans `requetes_index.qlf` : la commande le régénère puis le charge |
| rendement : annotations justifiées et exploitables par heure CPU, par classe d'usage | `serie` | codes conclus, de statut `etabli` ou `conditionnel` (justifiée ; les `etabli` comptés à part) ; `exploitabilite.exploitable` (exploitable) |
| coût par millier d'annotations exploitables, et de justes estimées | `serie` | tarif × heures CPU par annotation × 1 000 ; justes estimées = exploitables × précision (`--precision`, la précision de la vue, § 4.1) |

Le tarif est un **paramètre** (`--tarif`, avec `--devise` et `--date-tarif` : il est cité avec sa date). Sans lui, la section dit `non_mesure`.

## Ce que les mesures ne disent pas (limites écrites)

- **Index et `.qlf`.** La commande appelle toujours `codage:coder/5` en mode `indexe` : le mode `exhaustif` n'est mesuré que par l'outil de
  variantes (qui appelle les prédicats internes du moteur sans les changer). Le chargement direct des sources de `requetes_index` n'existe pas dans la
  commande : « sans qlf » mesure régénération + chargement. Ce que le protocole appelle « `requetes_index` chargé ou non » est donc lu comme
  l'index des clés de `codage.pl` (indexe contre exhaustif) ; si l'intention était l'autre lecture, la mesure est celle du bloc `qlf`.
- **Caches.** Seul `memo(non)` (aucun mémo des appuis, aucune table de K) est un interrupteur du noyau ; les tables de `definitions.pl`,
  `lexique.pl`, `arbre.pl` (`:- table`) ne se désactivent pas sans toucher au code : non mesurées.
- **Préférence.** Elle est dans la recherche (noyau, raisonnement), non séparable (`docs/MESURE_ETAPES.md`, § 3).
- **Parallélisation.** Chaque processus charge sa copie de K et de la base (mémoire ×P, aucun partage) : l'efficacité de bout en bout est
  donc dominée par le chargement ; la section donne aussi le mur « en régime » (le plus long des lots, chargement exclu).
- **CPU de l'analyseur externe.** Lu dans `/proc/self/stat` (processus enfants attendus, au 1/100 s).
- **Machine.** Le rapport porte le processeur, les cœurs, la mémoire, le noyau, la version de SWI-Prolog, la charge au départ et un
  indicateur de conteneur. Une mesure dans un conteneur partagé est à marquer comme telle dans le rapport.
- **Médianes.** Pour chaque grandeur, la médiane des répétitions de la médiane (ou du centile) de chaque répétition, avec minimum et maximum.
- **Document interrompu** (délai, erreur) : compté à part, jamais dans une médiane.

## Lecture des fichiers volumineux (flux)

`s.jsonl`, la sortie du moteur, pèse plusieurs centaines de Mo (847 Mo pour 400 documents : les preuves en font l'essentiel). L'agrégateur le lit
**une ligne à la fois** et ne garde par document que ce qu'il emploie : identifiant, erreur, interruption, nombres de codes justifiés, établis et
exploitables, classes d'usage des exploitables. La comparaison d'identité série/parallèle (I9) se fait ligne à ligne par empreinte (SHA-256 de la ligne
sans `couts_ms`), sans garder les lignes. Les grandeurs et leurs définitions ne changent pas ; sur l'essai court, `rapport.json` est identique à celui de
l'ancienne lecture (qui chargeait le fichier entier, et dépassait la pile de 1 Go sur 847 Mo). Les fichiers de mesure par étape, d'entrée et des
variantes sont petits et restent lus en entier. Test : `tests/test_agreger_mesures.pl`.

## Fichiers produits sous `--sortie`

`entree.jsonl`, `parametres.json`, `serie_rN/`, `par_P/rN/proc_I/`, `qlf_absent/`, `base_sans_qlf/` (copie), `variantes/`, `construction/`, puis
`rapport.json` et `tableau.md`. Chaque exécution garde `time.txt` (`/usr/bin/time -v`), `stdout.txt`, `stderr.txt`, `s.jsonl` (la sortie du moteur),
`s.manifeste.json` et `s.mesures_etapes.jsonl`. La sortie ne s'écrase jamais.
