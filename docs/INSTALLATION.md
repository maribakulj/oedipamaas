# Installation de l'environnement de développement

Commandes exécutées et vérifiées le 23 novembre 2026 (Ubuntu 24.04, Python 3.13). Les sources, la base compilée et
les corpus vont dans `/home/user/donnees/`, hors du dépôt.

## Outils

SWI-Prolog ≥ 9.2 est nécessaire pour Janus : les paquets Ubuntu (9.0.4) sont trop anciens, on prend le PPA officiel.

```bash
add-apt-repository -y ppa:swi-prolog/stable
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y swi-prolog-nox
pip install janus-swi pytest
pip install -e .
```

Version obtenue : SWI-Prolog 11.0.0.

Ces commandes prennent la version courante du PPA, qui change : elles ne retrouvent plus 11.0.0 (le PPA retire les anciennes
versions). Pour travailler dans les mêmes conditions que la CI, voir « CI : versions de référence et compatibilité »
(`outils/ci/installer_swipl.sh`, `outils/ci/requirements-ci.txt`).

## Sources

```bash
mkdir -p /home/user/donnees && cd /home/user/donnees
GIT_LFS_SKIP_SMUDGE=1 git clone --depth 1 https://github.com/iconclass/data iconclass-data
curl -sSfLO https://wordnetcode.princeton.edu/3.0/WNprolog-3.0.tar.gz
curl -sSfLO https://wordnetcode.princeton.edu/3.0/WordNet-3.0.tar.gz
tar xzf WNprolog-3.0.tar.gz && tar xzf WordNet-3.0.tar.gz
```

Commit d'Iconclass utilisé : `0595358b0e6e1635f254124ca37db49091102614`.

## Base compilée

```bash
B=/home/user/donnees/base && mkdir -p $B
python3 -m oedipamaas.socle.compiler_iconclass /home/user/donnees/iconclass-data $B
python3 -m oedipamaas.socle.compiler_wordnet /home/user/donnees/prolog /home/user/donnees/WordNet-3.0/dict $B
python3 -m oedipamaas.socle.compiler_ressources /home/user/donnees/ressources $B   # demande xlrd (compilation)
(cd $B && swipl -g "qcompile('iconclass.pl'), qcompile('wordnet.pl'), qcompile('ressources.pl')" -t halt)
python3 -m oedipamaas.socle.construire_base $B
```

## Tests

```bash
export ICONCLASS_DATA=/home/user/donnees/iconclass-data
export WORDNET_PROLOG=/home/user/donnees/prolog
export WORDNET_DICT=/home/user/donnees/WordNet-3.0/dict
python3 -m pytest -q
```

Sans ces variables, les tests qui demandent les données réelles sont sautés.

## Analyseur syntaxique (UDPipe 1)

Compilé depuis les sources (branche `stable`, version 1.4.0, commit `a0e72fc`) ; modèles UD 2.5 de LINDAT.

```bash
cd /home/user/donnees
GIT_LFS_SKIP_SMUDGE=1 git clone --depth 1 --branch stable https://github.com/ufal/udpipe udpipe-src
(cd udpipe-src/src && make -j8 exe)
mkdir -p udpipe-modeles && cd udpipe-modeles
B=https://lindat.mff.cuni.cz/repository/bitstream/handle/11234/1-3131
curl -sSfLO $B/french-gsd-ud-2.5-191206.udpipe
curl -sSfLO $B/english-ewt-ud-2.5-191206.udpipe
```

Empreintes : `french-gsd-ud-2.5-191206.udpipe` `3b10b4c8…bea30`, `english-ewt-ud-2.5-191206.udpipe`
`784bd0fa…d9957`. **Licence des modèles : CC BY-NC-SA 4.0 (non commerciale)** — voir `DECISIONS.md` (D7).

```bash
export OEDIPAMAAS_UDPIPE=/home/user/donnees/udpipe-src/src/udpipe
export OEDIPAMAAS_MODELES=/home/user/donnees/udpipe-modeles
```

## La CI et les extraits redistribuables

La CI (`.github/workflows/tests.yml`) n'a pas les ressources intégrales : elles ne sont pas toutes redistribuables, et elles sont
volumineuses. Elle a deux jobs.

- `tests` : `python -m pytest -q` avec `OEDIPAMAAS_K_SAUTER=1`. Les tests qui demandent les ressources intégrales sont sautés, la
  tranche verticale de K (`test_k_verticale`) explicitement. **Ce job ne qualifie rien.** Il clone l'historique complet
  (`fetch-depth: 0`) : des tests prennent leur référence dans un commit passé. Chaque groupe ou test plunit dont
  la condition est fausse, et chaque saut écrit (« SAUTÉ », « saute : »...), est un avertissement `SautPlunit` dans le compte rendu de
  pytest (`tests/plunit_sauts.pl`) ; un contrôle omis dans le corps d'un test réussi avec une autre formulation, ou sans rien écrire,
  n'est pas signalé. Une condition qui lève une erreur ou appelle un prédicat inexistant fait échouer le test.
- `chaine-complete-sur-extraits` : la chaîne complète sur de petits extraits **redistribuables** (`tests/donnees_ci/`, moins de 2 Mo ;
  la licence de chacun est dans son dossier et dans `tests/donnees_ci/LICENCES.md`) : base compilée
  (`outils/ci/construire_base_ci.sh`), K (`swipl oedipamaas/k/construire.pl --config oedipamaas/k/configs/ci.pl --sortie DOSSIER`,
  lancé depuis la racine du dépôt), lecteur UDPipe, commande publique (noyau 0.4, protocole 1.1) sur dix descriptions (cinq françaises,
  cinq anglaises, écrites pour ce jeu), validateur du protocole, preuves vérifiées. Elle ne dit rien de la justesse ni de la couverture
  des codes. Un prérequis absent y est un échec (`OEDIPAMAAS_CI_CHAINE=1`), jamais un saut. Le jeu étant un extrait, le K de la CI déclare
  `perimetre_restreint` (un lexique partiel pour le français et l'anglais) et porte `usage(tests)` (la commande ne l'accepte qu'avec
  `--k-essai`) ; les trois maillons dérivés du code de la base de la CI (`libelles_lus`, `definitions_index`, `requetes_index`) sont produits
  par `outils/base/reconstruire_chaine.pl --tout --udpipe --base-ci`, puis contrôlés (`--controle`), et le lot est refusé (`index_perime`) si l'un manque
  de son empreinte de code.

Le lecteur : les modèles d'UDPipe (CC BY-NC-SA 4.0) ne se redistribuent pas. Le job compile UDPipe depuis son commit épinglé
(`a0e72fc`, mis en cache) et télécharge les deux modèles depuis LINDAT à chaque exécution, avec contrôle de l'empreinte SHA-256
(celles de la section « Analyseur syntaxique ») ; un modèle dont l'empreinte diffère fait échouer le job. Aucun modèle n'est dans
le dépôt ni dans un cache. Écarts de la base de la CI avec la base intégrale : les libellés d'Iconclass sont lus par UDPipe 1 et non par
Stanza ; Iconclass, WordNet, WOLF, DBnary et l'AAT sont des extraits.

Les liens morphosémantiques de WordNet (`morphosemantic-links.xls`, Princeton ; 17 739 liens) : leur licence n'est pas vérifiée (le README
de Princeton n'en mentionne aucune), le fichier n'est donc **pas redistribué**, et la CI suit le précédent des modèles d'UDPipe. Les jobs
qui construisent la base (`chaine-complete-sur-extraits` et `compat-swipl`) le téléchargent à chaque exécution depuis
`https://wordnetcode.princeton.edu/standoff-files/morphosemantic-links.xls` (`curl --fail`, avec reprises), contrôlent son SHA-256
(`6fd954785e04295c62ab7dd81a802f4bc53ce90e39a1fa0e33e23cd3db99068b`, variable `SHA_MORPHOSEM` du workflow) et ne le gardent nulle part :
ni dans le dépôt, ni dans un cache, ni dans un artefact. `outils/ci/construire_base_ci.sh` l'exige (`OEDIPAMAAS_MORPHOSEM_XLS`, le chemin du
fichier, et `SHA_MORPHOSEM`, l'empreinte attendue) et compile `ressources.pl` AVEC les liens : un fichier absent, ou d'une autre empreinte,
fait échouer la construction, **sans repli** vers `--sans-morphosemantique` (l'option de `compiler_ressources.py` reste, pour qui n'a pas le
fichier et le dit ; la CI ne l'emploie plus). Le détecteur C22, à venir (il n'est pas encore dans main), exigera `ressources:morphosem/5` chargé et non vide. `xlrd` (2.0.2), qui lit le
`.xls`, est dans l'environnement épinglé de la CI (`outils/ci/requirements-ci.in`) : dépendance de compilation déjà déclarée
(`pyproject.toml`, extras `compilation`), non une dépendance nouvelle du projet.

Les extraits viennent du script `outils/ci/extraire_donnees_ci.py`, qui lit les ressources intégrales et redonne les mêmes octets
(`--verifier` le contrôle) ; `tests/donnees_ci/MANIFESTE.json` porte les empreintes des sources et des extraits.

```bash
python3 outils/ci/extraire_donnees_ci.py --donnees /home/user/donnees          # régénère tests/donnees_ci/ (environ 3 minutes)
python3 outils/ci/extraire_donnees_ci.py --verifier --donnees /home/user/donnees   # compare, sans rien écrire
OEDIPAMAAS_MORPHOSEM_XLS=/home/user/donnees/ressources/morphosemantic-links.xls \
  SHA_MORPHOSEM=6fd954785e04295c62ab7dd81a802f4bc53ce90e39a1fa0e33e23cd3db99068b \
  bash outils/ci/construire_base_ci.sh /tmp/base_ci                            # la base de la CI (demande UDPipe, xlrd et le fichier des liens)
OEDIPAMAAS_CI_CHAINE=1 python3 -m pytest -q tests/test_donnees_ci.py tests/test_chaine_ci.py
```

## CI : versions de référence et compatibilité

**Pourquoi.** Le 14 décembre 2026, le PPA `ppa:swi-prolog/stable` est passé d'une version 11.0.x à 11.0.3 (publiée le 14 décembre 2026 à 11 h 20 UTC)
entre la CI d'une PR et celle de sa fusion, et un test a échoué : l'environnement de validation avait changé sans que personne l'ait décidé. La CI distingue donc
deux familles de jobs (`.github/workflows/tests.yml`).

| Famille | Jobs | Rôle | Bloquant |
|---|---|---|---|
| **Référence** | `tests`, `chaine-complete-sur-extraits` | Versions fixées et contrôlées : une même entrée donne le même environnement, aujourd'hui comme dans un an | oui |
| **Compatibilité** | `compat-swipl (stable)`, `compat-swipl (devel)` | Mêmes tests avec le SWI-Prolog le plus récent du PPA officiel, sans version : dit à l'avance ce que la prochaine montée va casser | **non** |

### Ce qui est fixé, et comment

| Élément | Fixé par | Où |
|---|---|---|
| SWI-Prolog | version, URL et SHA-256 de l'archive officielle des sources ; compilé par `outils/ci/installer_swipl.sh` ; en cache | `outils/ci/versions.conf` |
| Python | version corrective exacte (`actions/python-versions` publie chacune) | `outils/ci/versions.conf` |
| Paquets pip, directs et transitifs, et setuptools | versions exactes **et** empreintes SHA-256, `--require-hashes --no-build-isolation --no-cache-dir` | `outils/ci/requirements-ci-build.in` et `requirements-ci.in` (la décision), les `.txt` du même nom (générés par `outils/ci/regenerer_requirements_ci.sh`) |
| Actions GitHub | SHA de commit, le tag en commentaire (`actions/checkout`, `setup-python`, `cache`) | `.github/workflows/tests.yml`, `.github/actions/environnement-ci/action.yml` |
| UDPipe et ses modèles | commit et SHA-256 (déjà le cas) | `.github/workflows/tests.yml` |
| Liens morphosémantiques de Princeton (`morphosemantic-links.xls`) | URL et SHA-256, téléchargés à chaque exécution, jamais gardés (comme les modèles) | `.github/workflows/tests.yml` (`MORPHOSEM_URL`, `SHA_MORPHOSEM`) |
| Contrôle | `outils/ci/verifier_versions.sh` échoue si l'environnement effectif diffère de ce qui est déclaré | étape « Contrôle des versions effectives » |

`outils/ci/verifier_versions.sh` contrôle : la version de SWI-Prolog (mode référence) ; sa **provenance** (la marque laissée par
l'installateur porte la SHA-256 déclarée, donc un autre `swipl` du PATH est refusé même à la bonne version) ; la version de
Python ; chaque paquet pip à la version exacte, et `pip check` ; que `janus_swi` s'importe (sans quoi `pytest.importorskip` SAUTE
les tests qui l'exigent, sans erreur) et qu'il charge le **même** SWI-Prolog que `swipl` (version, dossier d'installation et
`libswipl` effectivement chargée) ; que les bibliothèques de SWI-Prolog que le moteur charge se chargent (une dépendance de
compilation absente les retire sans bruit : `libutf8proc-dev` pour `library(unicode)`, constaté). En mode `--compat`, la version de
SWI-Prolog est relevée dans le résumé du job sans être comparée ; tout le reste reste strict.

Pourquoi `--no-build-isolation --no-cache-dir`, et setuptools à part (Python 3.12 et suivants n'embarquent plus setuptools : sans lui, la compilation de `janus-swi` échoue, constaté) : `janus-swi` n'a pas de roue pour Linux, il est compilé à l'installation **contre
le SWI-Prolog présent** (`setup.py` : `swipl` du `PATH` ou variable `SWIPL`, SWI-Prolog 9.1.12 ou plus) ; d'après le README et le `setup.py`, il n'y a pas de table de
correspondance entre versions de `janus-swi` et de SWI-Prolog, c'est la compilation qui les lie. Un cache de pip réemploie une roue
compilée contre un autre SWI-Prolog (constaté pendant l'étude : `verifier_versions.sh` l'a signalé). Le `pyproject.toml` de
`janus-swi` demande en outre `setuptools` et `setuptools-scm` sans version : on donne le premier épinglé et on n'a pas besoin du
second (le `setup.py` fixe la version).

### Mettre un poste de développement dans les mêmes conditions

```bash
sudo apt-get install -y cmake ninja-build gcc g++ pkg-config m4 libgmp-dev libssl-dev libpcre2-dev zlib1g-dev \
     libutf8proc-dev libncurses-dev libedit-dev libyaml-dev libdb-dev libarchive-dev
bash outils/ci/installer_swipl.sh "$HOME/swipl-ref"            # environ 3 à 5 minutes, 25 Mo
export PATH="$HOME/swipl-ref/bin:$PATH"
python -m pip install --no-cache-dir --require-hashes --no-deps -r outils/ci/requirements-ci-build.txt   # setuptools d'abord
python -m pip install --no-cache-dir --require-hashes --no-build-isolation -r outils/ci/requirements-ci.txt
python -m pip install --no-cache-dir --no-deps --no-build-isolation -e .
bash outils/ci/verifier_versions.sh --reference --provenance   # doit finir par « Versions conformes »
```

### Le job de compatibilité

- **Versions** : `stable` (la dernière version stable du PPA) et `devel` (la dernière version de développement), soit deux jobs
  (`compat-swipl (stable)` et `compat-swipl (devel)`), chacun jouant les deux suites (tests sans données, puis chaîne complète sur
  extraits). Les paquets pip restent épinglés : la seule variable est SWI-Prolog.
- **Déclencheurs** : chaque PR (on voit la casse au moment de la PR, pas de la fusion), chaque lundi à 05:17 UTC, et à la demande
  (`workflow_dispatch`). Pas sur `push` : la PR couvre la branche.
- **Non bloquant** : il ne doit pas figurer parmi les contrôles obligatoires de la branche (réglage GitHub : Settings, Branches,
  règle de protection de `main`, « Require status checks » ; à vérifier à la mise en place). On n'utilise PAS `continue-on-error` au
  niveau du job : il rendrait le job vert et cacherait l'échec.
- **Visible** : le job est rouge dans la PR ; l'étape « Verdict » écrit dans le résumé du job quelle suite a échoué ; la version
  effective est dans le résumé (étape « Contrôle des versions effectives ») ; sur la CI planifiée, GitHub prévient l'auteur du
  dernier changement de l'horaire. Aucun ticket n'est ouvert automatiquement (pas d'écriture du workflow sur le dépôt).
- **Lecture d'un échec** : (1) la version effective du résumé ; (2) si les tests de référence passent et que ceux-ci échouent, le code
  ou un test dépend d'un comportement de SWI-Prolog qui a changé ; (3) on corrige le code, la référence ne bouge pas ; (4) on monte
  la référence quand le job `stable` est vert et que la montée est décidée (ci-dessous).

### Monter la version de référence : une décision, consignée

Aucun automatisme ne change `versions.conf`. Procédure :

1. Condition : `compat-swipl (stable)` est vert sur `main` pour la version visée, et la propriétaire a décidé la montée.
2. Une seule PR, intitulée « Montée de la référence SWI-Prolog X vers Y », qui change : `SWIPL_VERSION`, `SWIPL_URL` et
   `SWIPL_SHA256` de `outils/ci/versions.conf` (l'empreinte se calcule sur l'archive téléchargée
   `curl -sSfL URL | sha256sum` et se recoupe avec le `SWIPL_CHECKSUM` du Dockerfile de l'image officielle,
   `https://raw.githubusercontent.com/SWI-Prolog/docker-swipl/master/Y/trixie/Dockerfile`) ; `SWIPL_RECETTE` repasse à 1 ; si
   `janus-swi` ou un paquet pip doit changer, `requirements-ci.in` puis `outils/ci/regenerer_requirements_ci.sh` ; une ligne au
   journal ci-dessous ; une entrée dans `DECISIONS.md`.
3. La CI de cette PR est la preuve : les jobs de référence tournent avec la nouvelle version et le contrôle de versions les y oblige.
4. À la fusion, les postes de développement se mettent à niveau (« Mettre un poste de développement… »).
5. Les montées de Python (`PYTHON_VERSION`), des paquets pip et des actions suivent la même procédure (une PR, une ligne au journal).

### Journal des versions de référence

| Date | SWI-Prolog | Python | Décision | Raison |
|---|---|---|---|---|
| 2026-12-14 | 11.0.0 | 3.13.18 | **retenue par la propriétaire le 14/12, sous condition de compatibilité établie** ; condition vérifiée : les jobs de référence `tests` et `chaine-complete-sur-extraits` passent sur 11.0.0 compilé (commit 56bf47f) | version du poste de développement ; la version du PPA, 11.0.3, cassait un test (corrigé par la PR 33) ; la compatibilité avec 11.0.3 reste vérifiée en parallèle (`compat-swipl`) |

### Observations du job de compatibilité

- **14/12, commit 56bf47f, `compat-swipl (stable)`, SWI-Prolog 11.0.3** (job 151854102064) : échec par dépassement de
  délai. `tests/test_regression_03.py::test_un_autre_ecart_n_est_pas_masque_par_inc3` lance `swipl cas.pl`, qui n'a pas
  répondu en 210 s. La suite entière a pris 475 s dans ce job, contre 297 s pour le job `tests` de `main` sur 11.0.3.
  - Non reproduit : en local, sur 11.0.3 compilé, le test prend 0,25 s ; 215 exécutions (15 seules, puis 200 par deux en
    parallèle) passent toutes, sans dépassement.
  - Le même job, sur le commit précédent, échouait exactement sur la régression connue (« Illegal cut ») : il détecte
    bien les régressions.
  - Cause inconnue (charge du runner, ordonnancement, ou défaut intermittent de 11.0.3). Une relance du job a été refusée
    (droits). **Cette observation ne justifie ni un délai plus long ni une désactivation du test** (décision du 14/12) :
    elle se surveille ; une récurrence ouvrirait une étude instrumentée.

### Ce que la CI ne peut pas fixer

- **L'image du runner.** `runs-on: ubuntu-24.04` désigne une image que GitHub met à jour régulièrement
  (https://github.com/actions/runner-images/blob/main/images/ubuntu/Ubuntu2404-Readme.md : « Image Version 20261129.29.1 » le
  14 décembre 2026). Rien dans un workflow ne permet de la fixer : ni les paquets système, ni le noyau, ni gcc, ni le `pip` fourni
  avec Python. Le label `ubuntu-24.04` fixe la distribution, pas l'image.
- **Les paquets Ubuntu** installés par `apt` pour compiler SWI-Prolog (`libgmp`, `libssl`, `libpcre2`, `libutf8proc`…), et les
  bibliothèques d'exécution que le binaire en cache charge. Une mise à jour de sécurité d'un de ces paquets est possible entre
  deux exécutions ; une incompatibilité ABI est improbable à l'intérieur d'une version d'Ubuntu, et le contrôle de versions charge
  les bibliothèques de SWI-Prolog pour la détecter. Les fixer demanderait un conteneur à digest fixe : voir « Options écartées ».
- **Les services extérieurs** : `www.swi-prolog.org` (archive des sources), PyPI, LINDAT (modèles d'UDPipe), Princeton (`wordnetcode.princeton.edu` : liens morphosémantiques), GitHub. Un échec de
  téléchargement est un échec de la CI, jamais un repli. L'archive de SWI-Prolog est contrôlée par SHA-256 ; garder une copie de
  l'archive et des modèles hors de GitHub est une option laissée à la propriétaire.
- **Le cache de GitHub** : il est purgé après sept jours sans accès, et limité à 10 Go par dépôt ; un cache créé par une PR n'est lisible que par cette PR
  (https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching). La CI recompile alors SWI-Prolog
  (3 à 5 minutes), sans changer de version : le cache n'est qu'un gain de temps, jamais une source de vérité.
- **La CI planifiée** ne tourne que sur la branche par défaut (elle n'existe qu'après la fusion de ce changement) et peut être retardée
  aux heures de charge ; dans un dépôt public, GitHub la désactive après 60 jours sans activité
  (https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows).

### Options écartées pour fixer SWI-Prolog (étude du 14 décembre 2026)

| Option | Constat vérifié | Verdict |
|---|---|---|
| Paquets `.deb` versionnés du PPA | Le PPA retire les anciennes versions : le `.deb` de `11.0.0` répond 404 (publication retirée le 26 novembre) ; celle de `11.0.1` est retirée depuis le 10 décembre ; celle de `11.0.2` est programmée pour le 15 décembre (API Launchpad : `date_removed`, `scheduled_deletion_date`). Avant `11.0.0`, les versions `10.0.x` ont suivi le même sort | écartée : non reproductible |
| Image Docker officielle `swipl` | Les étiquettes `11.0.0`, `11.0.1`, `11.0.2` existent avec digest ; `11.0.3` n'existe pas encore ; image Debian trixie, non Ubuntu ; Python et gcc à installer dans le conteneur ; tags reconstruits (11.0.0 poussée le 24 novembre, 6 jours après la version) ; limite de tirages anonymes de Docker Hub | possible, plus invasive : tous les jobs deviennent des jobs de conteneur, Python n'est plus celui de `setup-python` |
| Snap | « As of SWI-Prolog 9.3.26, SWI-Prolog moved to Flatpak. No new snap images will be provided » | écartée : pas de 11.x |
| Flatpak | Paquet Flathub `org.swi_prolog.swipl` ; pas d'en-têtes ni de bibliothèque pour compiler `janus-swi` documentés ; non adapté à la ligne de commande | écartée |
| conda-forge | `swi-prolog` s'arrête à 10.0.0 ; pas de `janus-swi` | écartée |
| Compilation depuis l'étiquette git `V11.0.0` | Même résultat que l'archive, mais sous-modules à cloner, plus lent, sans empreinte d'archive | écartée au profit de l'archive |

Sources de ce tableau (consultées le 14 décembre 2026) :
- PPA : `https://api.launchpad.net/devel/~swi-prolog/+archive/ubuntu/stable?ws.op=getPublishedSources&source_name=swi-prolog` (et
  `ws.op=getPublishedBinaries`), `https://launchpad.net/~swi-prolog/+archive/ubuntu/stable/+files/swi-prolog-nox_VERSION-nobleppa2_amd64.deb`.
- Docker : `https://hub.docker.com/v2/repositories/library/swipl/tags`,
  `https://raw.githubusercontent.com/docker-library/official-images/master/library/swipl`,
  `https://raw.githubusercontent.com/SWI-Prolog/docker-swipl/master/11.0.0/trixie/Dockerfile` (son `SWIPL_CHECKSUM` est la SHA-256 de
  l'archive de `versions.conf`), `https://docs.docker.com/docker-hub/usage/pulls/` (100 tirages anonymes par 6 heures et par adresse).
- Archives des sources : `https://www.swi-prolog.org/download/stable/src/` ; étiquettes git : `https://github.com/SWI-Prolog/swipl-devel`
  (`V11.0.0`, `V11.0.3`).
- Snap et Flatpak : `https://www.swi-prolog.org/build/snap.html`, `https://www.swi-prolog.org/build/flatpak.html`.
- conda-forge : `https://api.anaconda.org/package/conda-forge/swi-prolog`.
- `janus-swi` : `https://pypi.org/project/janus-swi/` (README, « SWI-Prolog 9.1.12 or later ») et le `setup.py` de l'archive source 1.5.3.

## Avant publication : campagne intégrale obligatoire

**Aucune publication sans une campagne intégrale réussie sur le commit publié.** La campagne lance toute la suite sur les ressources
intégrales, **sans aucune variable de saut ni de réduction** (`OEDIPAMAAS_K_SAUTER`, `OEDIPAMAAS_CAS_GENERATIFS`, `SEMREF_N`, etc.
sont retirées de l'environnement, et le journal le dit), refuse de commencer si une ressource, UDPipe ou le fichier des liens morphosémantiques
de Princeton manque, vérifie que les extraits de la CI se reproduisent, et range un journal daté :

```bash
outils/campagne_integrale.sh            # journal dans /home/user/donnees/campagnes/campagne_AAAAMMJJ_HHMMSSZ_COMMIT.log (environ 25 minutes)
```

**Les liens morphosémantiques.** La chaîne sur extraits que la campagne inclut construit la base de la CI avec `outils/ci/construire_base_ci.sh`,
qui exige `morphosemantic-links.xls` (sans repli). La campagne pose donc `OEDIPAMAAS_MORPHOSEM_XLS` (par défaut
`/home/user/donnees/ressources/morphosemantic-links.xls`, ou le dossier des données de la campagne, `OEDIPAMAAS_DONNEES` ; surchargeable par
l'environnement) et `SHA_MORPHOSEM`, que le script **lit dans `.github/workflows/tests.yml`** (une seule source de vérité avec la CI ; elle ne se
surcharge pas). Le fichier fait partie des prérequis vérifiés au départ : absent, ou d'une autre empreinte, la campagne s'arrête avec le code 2,
avant tout test, sans repli vers une base sans liens. Le fichier vient de Princeton
(`https://wordnetcode.princeton.edu/standoff-files/morphosemantic-links.xls`) et reste hors du dépôt.

Codes de sortie : 0 tout réussi, aucun test sauté ; 1 des tests échouent ; 2 prérequis manquants ; 3 des tests sautés (un test sauté
n'est pas un test réussi) ; 4 les extraits ne se reproduisent pas. Chaque campagne ajoute une ligne à
`/home/user/donnees/campagnes/INDEX.tsv` (date, commit, arbre propre ou modifié, réussis, échoués, sautés, code, durée). On publie quand
la dernière ligne porte le commit publié, un arbre `propre` et le code 0. Une campagne qui échoue ou reste incomplète n'est ni effacée ni
refaite en silence : son journal reste.

## La commande de la V1 (Prolog seul)

```bash
export OEDIPAMAAS_UDPIPE=/home/user/donnees/udpipe-src/src/udpipe
export OEDIPAMAAS_MODELES=/home/user/donnees/udpipe-modeles
swipl oedipamaas/socle/commande.pl --base /home/user/donnees/base --texte "Saint Jérôme dans son étude." --langue fr
swipl oedipamaas/socle/commande.pl --base /home/user/donnees/base --entree documents.jsonl --sortie codes.jsonl
```

`documents.jsonl` : une ligne `{"id": …, "texte": …, "langue": "fr"|"en", "genre": …}` par document (la commande écrit le
protocole 1.8 : `docs/INTEGRATION_NOYAU.md`, § 3). **Ces deux exemples emploient le K historique**, le défaut sans `--k` ;
le K de production, les deux modes (opérationnel, exploratoire) et le genre absent sont décrits dans le `README.md`,
« Prise en main du moteur actuel ». Par défaut la commande passe par le lecteur C7 et le noyau (`"raisonneur":
"noyau-0.4"`, non qualifié pour la production) ; `--raisonneur historique-t1t2` donne l'ancien chemin T1/T2, une baseline
historique (sa sortie d'origine est dans le champ `historique`). Autres options : `--budget N` (300 000 appuis par
requête par défaut), `--delai-ms N` (30 000 ms par défaut ; un document interrompu garde ce qu'il a calculé et dit
pourquoi, `interruption` ; la garde dure, 2 × délai + 5 000 ms, donne l'erreur `delai_depasse`),
`--k historique|DOSSIER` (le K du noyau : l'adaptateur du K historique par défaut, sans convention, ou le dossier d'un K
compilé), `--k-convention d30` (conventions de la comparaison avec 0.3, K historique seulement), `--k-essai` (accepte un K dont
le manifeste porte `usage(tests)`, refusé sinon : `k_d_essai_refuse`, code 2), `--diagnostic`, `--genre G`, `--experience passe_narratif` (le noyau seulement ; expérimentale, désactivée par défaut : une sortie produite avec elle n'est pas la lecture par défaut et ne sert pas à l'entraînement de figure sans décision ; `docs/INTEGRATION_NOYAU.md`, « L'expérience du lecteur »), `--stanza DOSSIER` (modèles de Stanza, avec `OEDIPAMAAS_ANALYSEUR=stanza` ; aucun chemin par
défaut), `--aide`, `--version` ; une option inconnue donne le message d'usage et le code 2. Les tests de bout en bout
demandent en plus `OEDIPAMAAS_BASE=/home/user/donnees/base`.

Au premier chargement, la commande écrit dans le dossier de la base `requetes_index.qlf` (le chargement tombe de 5 à 7 s à
moins d'une seconde) et son empreinte `requetes_index.qlf.empreinte` ; le .qlf est régénéré, avec la raison sur la sortie
d'erreur, s'il est absent, plus ancien que la source ou que la base, d'une autre version de SWI-Prolog, ou s'il ne correspond
plus à son empreinte (le sha1 des octets de la source est toujours recalculé et comparé : environ 0,5 s à chaque lancement, soit 0,8 s au total
pour le chargement au lieu de 0,34 s ; aucun contrôle par la taille ni la date). Il n'est
jamais utilisé périmé en silence ; un dossier en lecture seule fait charger la source, avec un avertissement.

### La chaîne de la base : la produire, et ce que la commande en contrôle

Trois fichiers de la base sont le produit d'un programme du dépôt, en chaîne : leur contenu dépend du code qui les produit et de leurs
entrées.

| maillon | programme | entrées (fichiers de la base lus) |
|---|---|---|
| `libelles_lus.pl` : les libellés d'Iconclass analysés (parties, analyse syntaxique, type) | `outils/definitions/lire_libelles.pl` | `iconclass.qlf`, `wordnet.qlf` ; Stanza (D18 bis), ou, pour la CI et les essais, UDPipe 1 avec `OEDIPAMAAS_LIBELLES_UDPIPE=1` et `OEDIPAMAAS_LIBELLES_BASE_CI=1` |
| `definitions_index.pl` : les définitions, statuts et sens de chaque notation | `outils/definitions/compiler_definitions.pl` | `libelles_lus.pl`, `ressources.qlf`, `iconclass.qlf`, `wordnet.qlf` |
| `requetes_index.pl` : une requête compilée par notation et par langue (81 394 faits) | `outils/requetes/compiler_tout.pl` | `definitions_index.pl`, `libelles_lus.pl`, `ressources.qlf`, `iconclass.qlf`, `wordnet.qlf` |

Avant eux, un produit annexe, `noms_joints_index.pl` (le lexique des noms joints par une particule, lot 1 bis D1c :
`outils/noms_joints/construire_noms_joints.pl`, depuis `iconclass.qlf`, `wordnet.qlf` et `ressources.qlf`) : le lecteur le consulte
(« Joseph of Arimathaea » est un seul nom ; les noms relationnels de R-P3, « Noah's sons », `docs/CAMPAGNE_B_RP.md`, § 7) et son
absence est une erreur. `definitions_index.pl` et `requetes_index.pl` le lisent : il est dans
leurs entrées. Le script ci-dessous le construit s'il est périmé, s'il manque alors qu'un maillon est à refaire, ou avec `--tout`.

**Les produire** : un seul script, dans l'ordre, dans le dossier de la base (`iconclass.qlf`, `wordnet.qlf` et `ressources.qlf` y sont
déjà : « Base compilée », ci-dessus) :

```bash
export LANG=C.UTF-8 LC_ALL=C.UTF-8
swipl outils/base/reconstruire_chaine.pl $B             # à partir du premier maillon périmé ou absent ; rien si tout est à jour
swipl outils/base/reconstruire_chaine.pl $B --tout      # les trois maillons
swipl outils/base/reconstruire_chaine.pl $B --depuis=requetes_index      # ou definitions_index, libelles_lus
swipl outils/base/reconstruire_chaine.pl $B --controle  # ne reconstruit rien : dit les maillons périmés (code de sortie 1 s'il y en a)
swipl outils/base/reconstruire_chaine.pl $B --udpipe --base-ci    # libellés lus par UDPipe 1 : la CI et les essais, jamais une base de référence
swipl outils/base/reconstruire_chaine.pl $B --stanza-hors-d18bis    # expérience : Stanza autre que 1.10.1, jamais une base de référence
swipl outils/base/reconstruire_chaine.pl $B --sans-registre    # requetes_index sans C14 (la CI) ; sans cette option, $B/defauts_ressource.pl est exigé
swipl outils/requetes/defauts_ressource.pl REGISTRE.jsonl $B     # produit $B/defauts_ressource.pl (C14 ; registre des défauts de la ressource)
```

**Option `--coordination-classes`** (désactivée par défaut ; `docs/preuves/COORDINATION_DE_CLASSE.md` ; ses critères de mesure ne sont pas
tenus : `docs/mesures/COORDINATION_DE_CLASSE_2612.md`). `reconstruire_chaine.pl $B --coordination-classes` construit
`definitions_index.pl` et `requetes_index.pl` avec la règle ; la commande (et `calculer_typage.pl`) demande alors la même option, et
refuse la base sans elle. Sans l'option, rien ne change.

Le script supprime les dérivés du maillon qu'il refait (`.code.empreinte`, `.qlf`, et le `.pl` si c'est un lien : le fichier vers lequel
il pointe n'est jamais écrit), lance son programme (une étape qui échoue arrête tout, code 1), puis contrôle la chaîne obtenue comme le
fait la commande. Durées (4 cœurs) : `requetes_index` 1 à 2 minutes, `definitions_index` quelques minutes, `libelles_lus` des heures avec
Stanza (139 000 libellés ; mesuré : plus de 3 minutes par lot de 500 sur une machine chargée). Pour pouvoir refaire `libelles_lus` après
un changement du seul code de prétraitement ou de typologie (`libelles_iconclass.pl`), sans changer d'analyseur,
`OEDIPAMAAS_LIBELLES_ANALYSES=ANCIEN/libelles_lus.pl` (ou `--analyses=`) réemploie les analyses de l'ancien fichier pour tout texte déjà analysé (même langue,
même texte prétraité) et n'analyse que les textes nouveaux : 25 secondes, aucun texte nouveau, lors de la mesure du 07/12.

**L'analyseur des libellés.** Il est inscrit dans `libelles_lus.pl` (`analyseur_des_libelles/1`), dans `manifeste-libelles.json` et, par son
nom, dans `libelles_lus.code.empreinte` : `udpipe1`, ou Stanza avec sa version et l'empreinte de chaque fichier de modèles chargé. Des
analyses ne sont réemployées que si l'analyseur de l'ancien fichier est établi et égal à celui qui lirait les textes nouveaux ; un fichier
Stanza antérieur, qui n'inscrit ni version ni modèles, est refusé (il faut relire sans réemploi). Stanza et ses modèles s'installent par
l'extra `lecture` de `pyproject.toml` et `stanza.download` (dossier : `OEDIPAMAAS_STANZA`, à défaut `/home/user/donnees/stanza`) ; absents,
la reconstruction échoue avant de rien supprimer, sans repli vers UDPipe. Une version de Stanza autre que 1.10.1 (D18 bis) est refusée
de même ; `--stanza-hors-d18bis` (`lire_libelles.pl` : `OEDIPAMAAS_LIBELLES_STANZA_HORS_D18BIS=1`) l'admet pour une expérience, inscrite
dans `manifeste-libelles.json` (`stanza_hors_d18bis`) : ce n'est pas une base de référence. Pour garder une ancienne chaîne (une
référence), ne pas écraser le dossier : construire un dossier de liens vers les fichiers de la base, avec ses propres maillons.

**L'empreinte.** Chaque programme écrit, avec son produit, `PRODUIT.code.empreinte` : le sha256 du produit, de chaque fichier source
du dépôt que le programme a chargé (`source_file/1` à la fin de l'exécution, restreint au dépôt, trié par chemin relatif ; aucune liste
écrite à la main ; plus le script de Stanza), de chaque fichier de la base qu'il a lu (ses entrées, dont les maillons amont), les
paramètres (l'analyseur, la limite) et l'empreinte globale. Ces fichiers comprennent le compilateur (`requetes_iconclass.pl`,
`definitions.pl`, `libelles_iconclass.pl`, `arbre.pl`, `raisonnement.pl`…) mais aussi `oedipamaas.pl`, qui charge la base pour lui : toute
modification d'un de ces fichiers rend le maillon refusé tant qu'il n'est pas refait.

**Le contrôle.** Au chargement pour la commande et le codage (`oedipamaas:charger_noyau/3`, point d'entrée unique ; `codage.pl` et
`sortie_noyau.pl` ne chargent rien, ils lisent ce que ce point d'entrée a chargé), la commande compare l'empreinte de chacun des trois
maillons présents dans la base (0,5 à 1 s à chaque lancement : le sha256 de ~300 Mo) au code du dépôt qu'elle charge et aux fichiers de
la base, avant de charger quoi que ce soit. Elle **refuse** (code de sortie 2, `index_perime` ; hors de la commande, l'exception
`error(index_perime(Maillons, Texte), _)`) :

- si un fichier du code ou une entrée a changé ou disparu : le message nomme le maillon, chaque fichier (« `base:NOM` » pour une entrée) et
  la commande de reconstruction ; un maillon amont refait sans son aval rend l'aval périmé (ses entrées ont changé) ;
- si un maillon n'a pas d'empreinte de code (un produit d'avant ce contrôle), si elle est illisible ou altérée, ou si son `.pl` n'est plus
  celui qu'elle décrit (remplacé) ;
- si `requetes_index.pl` manque : erreur d'existence (il est chargé) ; un maillon amont absent est refusé par l'aval, qui l'a lu.

Pas de repli : une chaîne refusée n'est jamais servie. **Dérogation**, pour une expérience seulement (par exemple rejouer une mesure sur
l'ancienne chaîne) :

```bash
OEDIPAMAAS_INDEX_PERIME=accepter swipl oedipamaas/socle/commande.pl --base $B ...
```

La chaîne est alors servie, un avertissement est écrit sur la sortie d'erreur, et chaque résultat porte `versions.reglages.index_perime`
(une chaîne qui dit quels maillons et pourquoi ; protocole 1.1 : champ facultatif, absent d'un résultat obtenu avec une chaîne à jour,
même si la variable est posée). Toute autre valeur de la variable est une erreur. `versions.regles` n'empreint pas le compilateur de la
chaîne (la commande ne l'exécute pas) : la chaîne est identifiée par `versions.base` (le sha256 de l'index) et son lien avec le code par
ce contrôle. Tests : `tests/plunit/test_index_fraicheur.pl`.

**Limites.** (1) Le contrôle ne porte que sur la commande : les outils qui chargent l'index directement (`outils/vertical/coder.pl`,
`outils/graphes/coder_graphes.pl`, `outils/croise/croiser.pl`) ne le font pas. (2) Les autres fichiers de la base qui dépendent du code
du dépôt ne sont pas contrôlés : `lexique_index`, `propres_index`, `cles_index`, `alternatives_index`, `gabarits_index`, `cadres_index`
(`oedipamaas/socle/construire_base.py`, par Janus) et `sujets_index` (`outils/sujets/construire.pl`) ne servent qu'au raisonneur
historique (T1/T2) et à ses outils Python, jamais à la commande du noyau ; `iconclass.*`, `wordnet.*`, `ressources.*` sont des
conversions de ressources externes (`compiler_iconclass`, `compiler_wordnet`, `compiler_ressources`, Python) : leurs empreintes entrent
dans celles des maillons comme entrées, mais leur propre code de conversion n'est pas empreint. (3) Les fichiers de la base sont
empreints à la fin de l'exécution : une modification du code pendant l'exécution d'un programme producteur y est enregistrée telle qu'elle
est à la fin. (4) `compiler_tout.pl` est dans la liste : un moteur distribué sans `outils/` verrait ses maillons refusés (« absent »).

## Ressources de langue (D17)

Rapatriées dans `/home/user/donnees/ressources/` (hors dépôt). Les liens morphosémantiques sont compilés
(`compiler_ressources.py`, module `ressources`) ; les autres le seront à leur tour. Le moteur ne s'en sert qu'au fur et à
mesure de leur intégration, une à la fois, chacune avec sa mesure.

| Ressource | Source | Licence |
|---|---|---|
| Liens morphosémantiques de WordNet 3.0 | `https://wordnetcode.princeton.edu/standoff-files/morphosemantic-links.xls` | licence de WordNet 3.0 (Princeton) |
| VerbNet 3.3 | `https://verbs.colorado.edu/verb-index/vn/verbnet-3.3.tar.gz` | licence VerbNet 3.0 (vaut pour 3.X, University of Colorado) : usage, copie, modification et distribution permis, avec la mention de copyright et l'avertissement sur toute copie, citation de Kipper et al. 2008 (lu le 24/12/2026, `docs/CADRES_VERBAUX.md`, § 4) |
| FrameNet 1.7 | `https://raw.githubusercontent.com/nltk/nltk_data/gh-pages/packages/corpora/framenet_v17.zip` | Creative Commons Attribution 3.0 Unported |
| NomBank 1.0 | `https://raw.githubusercontent.com/nltk/nltk_data/gh-pages/packages/corpora/nombank.1.0.zip` | « distributed with permission » (NYU) ; les fichiers qui demandent une licence LDC (COMNOM, impression) ne sont pas inclus ; à reconfirmer avant toute redistribution |

```bash
R=/home/user/donnees/ressources && mkdir -p $R && cd $R
curl -sSLO https://wordnetcode.princeton.edu/standoff-files/morphosemantic-links.xls
curl -sSLO https://verbs.colorado.edu/verb-index/vn/verbnet-3.3.tar.gz
curl -sSLO https://raw.githubusercontent.com/nltk/nltk_data/gh-pages/packages/corpora/framenet_v17.zip
curl -sSLO https://raw.githubusercontent.com/nltk/nltk_data/gh-pages/packages/corpora/nombank.1.0.zip
```
