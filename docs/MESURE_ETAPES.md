# La mesure du coût par étape (lecteur, noyau, sélection)

Instrumentation facultative du moteur, demandée par le § 4.8 du protocole du banc comparatif
(`docs/mesures/BANC_COMPARATIF_CODAGE_LIBRE.md`). Code : `oedipamaas/socle/mesure_etapes.pl` ; point d'entrée :
`oedipamaas/socle/commande.pl` ; test : `tests/plunit/test_mesure_etapes.pl` ; script de mesure :
`outils/comparaisons/mesurer_performances.sh` (notice : `outils/comparaisons/MESURER_PERFORMANCES.md`).

## 1. Utilisation

    OEDIPAMAAS_MESURE_ETAPES=1 swipl oedipamaas/socle/commande.pl --base BASE --k K --entree E.jsonl --sortie S.jsonl

- Valeurs de `OEDIPAMAAS_MESURE_ETAPES` (casse et blancs extérieurs ignorés pour les valeurs reconnues) :
  - activée, sans chemin : `1`, `oui`, `yes`, `true`, `on`, `vrai`, `y` (donc aussi `TRUE`, `Yes`…) : en lot, les mesures vont dans
    `S.mesures_etapes.jsonl` (à côté de la sortie) ; avec `--texte`, sur la sortie d'erreur ;
  - désactivée : valeur vide, `0`, `non`, `no`, `false`, `off`, `faux`, `n` : aucune enveloppe n'est posée. `commande.pl` reconnaît les
    mêmes valeurs, sans casse, et ne charge alors pas `mesure_etapes.pl` ;
  - toute autre valeur non vide : le chemin du fichier de mesure.
- **Un fichier de mesure qui existe est refusé**, jamais écrasé en silence : relancer dans le même dossier (ou sur le même chemin) avec
  l'option active lève `permission_error(create, file, Chemin)` avant le lot, avec le message « le fichier des mesures existe :
  supprimez-le ou changez de sortie ». C'est voulu, et c'est la seule différence de comportement du moteur (hors mesures) entre avec et
  sans l'option.
- Le drapeau Prolog `oedipamaas_mesure_etapes` (`create_prolog_flag/3` avant `main`) a le même effet.
- Option absente : `commande.pl` ne charge pas `mesure_etapes.pl` et ne pose aucune enveloppe. La sortie est celle du code d'origine.

## 2. Ce qui est garanti

- **Aucun fichier du moteur n'est modifié** hors `commande.pl` (qui n'entre ni dans `versions.regles` ni dans l'empreinte de la chaîne de
  la base) : aucune règle du lecteur, du noyau, du vérificateur ni de la certification ; une base compilée avant ce changement reste
  fraîche (`index_perime` inchangé) ; `versions.regles` est le même avec et sans l'option.
- Les mesures sont posées par des **enveloppes** (`wrap_predicate/4`, comme `installer_mesures/0` de `oedipamaas.pl`) : le but est appelé tel
  quel (réussites, liaisons, échecs et exceptions inchangés), le temps passé est ajouté à l'étape à la sortie, à l'échec et à l'exception.
- Rien n'est écrit dans la ligne de sortie ni dans le manifeste : les lignes JSONL sont identiques avec et sans l'option, à leurs champs
  `couts_ms` près (des temps de mur, jamais identiques d'une exécution à l'autre).
- Le surcoût d'un appel enveloppé a été mesuré sur 200 000 appels d'un prédicat trivial : environ 4 microsecondes et 31 inférences. Un
  document appelle ses enveloppes quelques dizaines de fois, plus une fois par preuve vérifiée (425 vérifications pour le document le
  plus lourd de l'essai, soit moins de 2 ms sur 14 s de CPU) : négligeable devant le coût du noyau, mais compté dans les inférences de
  l'étape englobante.

## 3. La carte des frontières

| étape | prédicats enveloppés | ce que l'étape contient |
|---|---|---|
| analyseur (à part) | `udpipe:analyser_lot/4` | l'analyseur externe, une fois par langue pour tout le lot ; le CPU de ses processus enfants (`/proc/self/stat`, cutime + cstime, au 1/100 s) |
| lecteur | `oedipamaas:lire_la_figure/5` | l'interprétation de l'analyse en assertions (`interpretation:interpreter/8` : représentation, ancrage, récit rapporté) |
| noyau | `codage:coder/5`, `oedipamaas:preuves_avant_interruption/5` | l'indexation, la recherche des preuves, les statuts, la vérification des preuves |
| ↳ indexation (sous-étape) | `normalisation:enrichir/3`, `codage:candidates/5` | la normalisation du graphe et le choix des requêtes à essayer ; un appel d'`enrichir/3` fait hors de `coder/5` (recalcul du graphe par `oedipamaas:source_des_temoins`) est compté au noyau, sans appel de plus |
| ↳ raisonnement (sous-étape) | `satisfaction:satisfaire_lot/5` | la recherche des preuves (suffisantes, puis nécessaires) |
| ↳ verification (sous-étape) | `verificateur:verifier/6` | le vérificateur, une fois par preuve |
| sélection | `sortie_noyau:codes_vers_json/7` (l'arité que la commande appelle), `oedipamaas:usages_du_document/4`, `oedipamaas:valider_ligne/4`, `oedipamaas:ecrire_ligne/2` | la traduction des codes en sortie, les usages retenus (vues), le contrôle de la ligne par le protocole, l'écriture |
| ↳ ecriture (sous-étape) | `oedipamaas:ecrire_ligne/2` | la sérialisation et l'écriture de la ligne |
| chargement | `oedipamaas:charger_chemin/2`, `oedipamaas:choisir_k/2` | la base, l'index des requêtes, K, l'échauffement du noyau (qui appelle l'analyseur : enregistrement `analyseur` de phase `chargement`) |
| document (total) | `oedipamaas:une_ligne/5` (+ l'écriture) | le total d'un document ; `hors_etapes` = total moins lecteur, noyau, sélection |

Deux limites de la carte, dites plutôt que lissées :

- **La préférence n'est pas une étape séparée.** La politique de préférence entre preuves admissibles (`preference:cle_candidat/4`,
  option `preference(Nom)`) s'exécute dans la recherche, à chaque atome (`satisfaction:candidats_d_atome/5`) : son coût est dans le
  « raisonnement », donc dans le noyau. La séparer demanderait une enveloppe sur un prédicat appelé des milliers de fois par document
  (un biais de mesure), ou de toucher au noyau : non fait. L'étape « sélection » du protocole ne contient donc que les vues (usages),
  la traduction et le contrôle/écriture de la sortie.
- **Le CPU de l'analyseur externe** n'est pas dans `statistics(cputime)` : il est lu dans `/proc/self/stat` (processus enfants attendus,
  au 1/100 s). Son temps de mur est celui de l'enregistrement `analyseur`.

## 4. Le fichier `*.mesures_etapes.jsonl`

Une ligne JSON par enregistrement, `type` parmi :

- `chargement_k` : le coût du chargement de K (`choisir_k/2`), avant le lot (écrit au début du fichier) ;
- `lot_debut` : mode, raisonneur, version de SWI-Prolog, nombre de cœurs, mémoire (`rss`, `pic` en ko), CPU du processus depuis son démarrage ;
- `chargement` : le coût de `charger_chemin/2` (cpu_s, inferences, mur_s, cpu_enfants_s), la mémoire au repos (`rss_au_repos`), les
  prédicats d'étape introuvables (`etapes_absentes`, non vide avec `--raisonneur historique-t1t2`) ;
- `analyseur` : une par appel (phase `chargement` pour l'échauffement, `lot` sinon) : langue, nombre de textes, cpu_prolog_s, cpu_enfants_s, mur_s ;
- `document` : id, langue, cpu_s, inferences, mur_s du document, `etapes` {lecteur, noyau, selection}, `sous_etapes` {indexation,
  raisonnement, verification, ecriture}, `hors_etapes` ; chaque étape a `cpu_s`, `inferences`, `mur_s`, `appels` ;
- `lot_fin` : issue (`ok`, `echec`, `exception`), cpu_s, inferences, mur_s du lot, `cpu_enfants_s`, `cpu_processus_total_s`, mémoire (`rss`, `pic`).

Les temps sont en secondes, arrondis au microseconde ; la mémoire en ko (`VmRSS`, `VmHWM` de `/proc/self/status`). Un document dont
le délai doux interrompt une étape compte tout de même le temps passé jusqu'à l'interruption (l'enveloppe mesure aussi l'exception).

## 5. Limites

- **Relevés du 26/12 au 1/1 (limite datée).** Du protocole 1.9 (`8bc1ddff`, 26/12) jusqu'à la PR 196 (fusionnée le 1/1, `97d0a232`),
  les mesures sous-estiment la sélection (la traduction des codes, `codes_vers_json/7`, n'était pas enveloppée), gonflent « hors
  étapes » d'autant, et gonflent l'indexation (le recalcul du graphe des témoins y était compté). Les relevés de cette période ne se
  comparent pas à ceux d'après sur ces trois lignes. Relevés archivés concernés : **aucun trouvé, à vérifier**. Contrôle du 1/1 : les
  entrées datées de la période et repérées dans `conservation/REGISTRE_ARCHIVES.tsv` par leurs noms de mesure et de coût
  (`modes_2612/cout_modes.tar.xz`, `coord_classes_2512/mesure_banc_{2612,v06_2612,2712}`, `pivot_022_2612/mesure_banc_2612`,
  `campagne_b_rp/mesure_banc_2712`, `chemin_2612`, `portee_2712`, `figuration_2512/figuration_campb_2612`, FCR v0.8) ne montrent ni
  fichier `mesures_etapes` ni script qui pose l'option là où ils ont été lus ; `docs/mesures/` n'a pas de relevé par étapes daté de
  la période. Le reste de l'archive n'a pas été parcouru.
- Le raisonneur `historique-t1t2` n'a pas les étapes du noyau (ni `lire_la_figure/5`, ni `codage:coder/5`) : `chargement.etapes_absentes` nomme celles dont le prédicat n'est pas chargé, et les documents n'ont que leur total et la sélection. Ce chemin n'est pas testé ici.
- Linux seulement (`/proc`) : ailleurs, l'erreur d'existence est levée, jamais une mesure inventée.
- Une exception (délai doux, garde dure) qui traverse une enveloppe y est comptée puis relancée telle quelle ; le cumul repart de zéro à
  chaque document.
- La profondeur de chaque étape (qui évite de compter deux fois une étape qui s'appelle elle-même) revient toujours à 0 : l'enveloppe est
  posée par `setup_call_catcher_cleanup/4`, donc à la sortie déterministe, à l'échec (y compris après une dernière solution qui laissait
  un point de choix), à la coupure, à l'exception et à une alarme (`call_with_time_limit/3`) ; le chronomètre est arrêté pendant que la suite
  d'une sortie non déterministe s'exécute. Testé (`tests/plunit/test_mesure_etapes.pl`, blocs `enveloppes_d_etape` et
  `non_interference_interruptions`).

## Notes de la revue ciblée (20/12)

- `statistics(cputime)` compte le fil principal et les fils qu'il a joints : le CPU de `chargement_k` (environ 74 s) peut dépasser son
  temps de mur (environ 64 s).
- Près de l'échéance du délai, la sortie dépend de l'horloge, avec ou sans l'option (la phase interrompue peut être la lecture ou la
  compilation) : les tests comparent alors les lignes hors `couts_ms` et hors les champs qui nomment la phase.
