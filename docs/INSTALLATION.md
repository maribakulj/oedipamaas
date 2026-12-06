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
  tranche verticale de K (`test_k_verticale`) explicitement. **Ce job ne qualifie rien.**
- `chaine-complete-sur-extraits` : la chaîne complète sur de petits extraits **redistribuables** (`tests/donnees_ci/`, moins de 2 Mo ;
  la licence de chacun est dans son dossier et dans `tests/donnees_ci/LICENCES.md`) : base compilée
  (`outils/ci/construire_base_ci.sh`), K (`swipl oedipamaas/k/construire.pl --config oedipamaas/k/configs/ci.pl --sortie DOSSIER`,
  lancé depuis la racine du dépôt), lecteur UDPipe, commande publique sur dix descriptions (cinq françaises, cinq anglaises, écrites
  pour ce jeu), validateur du protocole, preuves vérifiées. Elle ne dit rien de la justesse ni de la couverture des codes.
  Un prérequis absent y est un échec (`OEDIPAMAAS_CI_CHAINE=1`), jamais un saut.

Le lecteur : les modèles d'UDPipe (CC BY-NC-SA 4.0) ne se redistribuent pas. Le job compile UDPipe depuis son commit épinglé
(`a0e72fc`, mis en cache) et télécharge les deux modèles depuis LINDAT à chaque exécution, avec contrôle de l'empreinte SHA-256
(celles de la section « Analyseur syntaxique ») ; un modèle dont l'empreinte diffère fait échouer le job. Aucun modèle n'est dans
le dépôt ni dans un cache. Écarts de la base de la CI avec la base intégrale : les libellés d'Iconclass sont lus par UDPipe 1 et non par
Stanza ; les liens morphosémantiques de Princeton (licence non vérifiée) ne sont pas compilés
(`compiler_ressources.py --sans-morphosemantique`) ; Iconclass, WordNet, WOLF, DBnary et l'AAT sont des extraits.

Les extraits viennent du script `outils/ci/extraire_donnees_ci.py`, qui lit les ressources intégrales et redonne les mêmes octets
(`--verifier` le contrôle) ; `tests/donnees_ci/MANIFESTE.json` porte les empreintes des sources et des extraits.

```bash
python3 outils/ci/extraire_donnees_ci.py --donnees /home/user/donnees          # régénère tests/donnees_ci/ (environ 3 minutes)
python3 outils/ci/extraire_donnees_ci.py --verifier --donnees /home/user/donnees   # compare, sans rien écrire
bash outils/ci/construire_base_ci.sh /tmp/base_ci                              # la base de la CI (demande UDPipe)
OEDIPAMAAS_CI_CHAINE=1 python3 -m pytest -q tests/test_donnees_ci.py tests/test_chaine_ci.py
```

## Avant publication : campagne intégrale obligatoire

**Aucune publication sans une campagne intégrale réussie sur le commit publié.** La campagne lance toute la suite sur les ressources
intégrales, **sans aucune variable de saut ni de réduction** (`OEDIPAMAAS_K_SAUTER`, `OEDIPAMAAS_CAS_GENERATIFS`, `SEMREF_N`, etc.
sont retirées de l'environnement, et le journal le dit), refuse de commencer si une ressource ou UDPipe manque, vérifie que les
extraits de la CI se reproduisent, et range un journal daté :

```bash
outils/campagne_integrale.sh            # journal dans /home/user/donnees/campagnes/campagne_AAAAMMJJ_HHMMSSZ_COMMIT.log (environ 25 minutes)
```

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

`documents.jsonl` : une ligne `{"id": …, "texte": …, "langue": "fr"|"en", "genre": …}` par document (protocole 1.0 :
`docs/INTEGRATION_NOYAU.md`, § 3). Par défaut la commande passe par le lecteur C7 et le noyau (`"raisonneur":
"noyau-0.3"`, non qualifié pour la production) ; `--raisonneur historique-t1t2` donne l'ancien chemin T1/T2, une baseline
historique (sa sortie d'origine est dans le champ `historique`). Autres options : `--budget N` (300 000 appuis par
requête par défaut), `--delai-ms N` (30 000 ms par défaut ; un document interrompu garde ce qu'il a calculé et dit
pourquoi, `interruption` ; la garde dure, 2 × délai + 5 000 ms, donne l'erreur `delai_depasse`),
`--diagnostic`, `--genre G`, `--stanza DOSSIER` (modèles de Stanza, avec `OEDIPAMAAS_ANALYSEUR=stanza` ; aucun chemin par
défaut), `--aide`, `--version` ; une option inconnue donne le message d'usage et le code 2. Les tests de bout en bout
demandent en plus `OEDIPAMAAS_BASE=/home/user/donnees/base`.

## Ressources de langue (D17)

Rapatriées dans `/home/user/donnees/ressources/` (hors dépôt). Les liens morphosémantiques sont compilés
(`compiler_ressources.py`, module `ressources`) ; les autres le seront à leur tour. Le moteur ne s'en sert qu'au fur et à
mesure de leur intégration, une à la fois, chacune avec sa mesure.

| Ressource | Source | Licence |
|---|---|---|
| Liens morphosémantiques de WordNet 3.0 | `https://wordnetcode.princeton.edu/standoff-files/morphosemantic-links.xls` | licence de WordNet 3.0 (Princeton) |
| VerbNet 3.3 | `https://verbs.colorado.edu/verb-index/vn/verbnet-3.3.tar.gz` | « distributed with permission of the author » (University of Colorado) ; à reconfirmer avant toute redistribution |
| FrameNet 1.7 | `https://raw.githubusercontent.com/nltk/nltk_data/gh-pages/packages/corpora/framenet_v17.zip` | Creative Commons Attribution 3.0 Unported |
| NomBank 1.0 | `https://raw.githubusercontent.com/nltk/nltk_data/gh-pages/packages/corpora/nombank.1.0.zip` | « distributed with permission » (NYU) ; les fichiers qui demandent une licence LDC (COMNOM, impression) ne sont pas inclus ; à reconfirmer avant toute redistribution |

```bash
R=/home/user/donnees/ressources && mkdir -p $R && cd $R
curl -sSLO https://wordnetcode.princeton.edu/standoff-files/morphosemantic-links.xls
curl -sSLO https://verbs.colorado.edu/verb-index/vn/verbnet-3.3.tar.gz
curl -sSLO https://raw.githubusercontent.com/nltk/nltk_data/gh-pages/packages/corpora/framenet_v17.zip
curl -sSLO https://raw.githubusercontent.com/nltk/nltk_data/gh-pages/packages/corpora/nombank.1.0.zip
```
