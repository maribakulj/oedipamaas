# Banc de compilation, vague 0 : strates, partition, tirage de développement

Spécification : `SPEC_V0.md` (dossier d'étude `compilation_A_1412/banc`). Prolog seul (SWI-Prolog), aucune dépendance
nouvelle. Les données produites vont sous `/home/user/donnees/banc_compilation/`, jamais dans le dépôt.

## Fichiers

| fichier | rôle |
|---|---|
| `strates.pl` | détecteur de strates S1 à S23 (S0 résiduel), famille iconographique, chargement de la base |
| `partition.pl` | groupes de fratrie, partition développement (25 %) / scellé, empreinte `h` |
| `tirage_dev.pl` | tirage de développement (quotas par strate x langue, quota croisé F-11) et programme principal |

Le détecteur lit seulement quatre prédicats d'accès, remplaçables par des faits jouets (`strates:libelle_brut/3`,
`strates:lecture/3`, `strates:parent/2`, `strates:mots_cles/3`, dynamic et multifile) : voir l'en-tête de `strates.pl`.
Il ne lit aucune sortie du compilateur. Seul `tirage_dev.pl` lit le statut, par l'index donné en paramètre.

## Exécution complète

Depuis la racine du dépôt. Prérequis : au moins 3 Go de mémoire disponible (`free -g`), puis `ulimit -v 4000000`.

```
export LANG=C.UTF-8 LC_ALL=C.UTF-8
ulimit -v 4000000
swipl -q -g tirage_dev:main -t halt outils/banc_compilation/tirage_dev.pl -- \
    --base=/home/user/donnees/base \
    --index=/home/user/donnees/etudes/compilation_A_1412/resultats/r1_c13_63/index_apres_63.pl \
    --sortie=/home/user/donnees/banc_compilation \
    --note="texte libre inscrit au manifeste (provenance des copies de la base, par exemple)"
```

- `--base` : dossier qui contient `iconclass.pl` et `libelles_lus.pl` (lus seulement). Pour ne pas dépendre d'une
  reconstruction de la base en cours, on peut donner un dossier qui contient des copies de ces deux fichiers.
- `--index` : l'index des compilations du code de main (`requete_compilee/8` ; les raisons sont le septième argument).
- `--sortie` : par défaut `/home/user/donnees/banc_compilation`.
- Compter environ deux minutes et 1,5 Go.

Sorties :

- `strates/strates.tsv` : une ligne par unité (notation, langue, strate de tirage, toutes les strates, famille) ;
- `partition/groupes.tsv` : groupe, partition, nombre de notations, nombre d'unités ;
- `developpement/echantillon.tsv` : l'échantillon (réservé à l'orchestrateur et aux mesures : il porte le statut) ;
- `developpement/MANIFESTE.json` : commande, version, commit, empreintes, graines, effectifs, quotas atteints, manques ;
- `SHA256SUMS.txt` : se vérifie par `cd SORTIE && sha256sum -c SHA256SUMS.txt`.

Reproductibilité : une seconde exécution avec la même commande redonne des fichiers identiques (le manifeste ne contient
ni horodatage ni durée ; il contient la commande, donc le chemin de sortie).

## Prédicats testables sans la base

```
swipl -q -g "use_module(outils/banc_compilation/strates)" ...
strates:strates_libelle(+Notation, +Langue, -Strates, -StrateTirage)
strates:famille(+Notation, -Famille)
partition:groupe(+Notation, -Groupe)
partition:partition_groupe(+Graine, +Groupe, -Partition)     % developpement | scelle
tirage_dev:raison_propre_primaire(+Raisons, -R)              % aucune s'il n'y a pas de raison propre
tirage_dev:tirer(+Unites, +Quotas, +Graine, -Echantillon)    % Unites : unite(N, L, StrateTirage, Statut, RaisonPrimaire, RaisonsVoisinage)
```

Les tests plunit sont dans `tests/plunit/test_banc_compilation*.pl` ; on les lance depuis `tests/plunit`.
